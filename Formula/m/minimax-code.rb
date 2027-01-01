class MinimaxCode < Formula
  desc "Terminal coding agent with MiniMax and bring-your-own-key models"
  homepage "https://github.com/MiniMax-AI/minimax-code"
  url "https://github.com/MiniMax-AI/minimax-code/archive/refs/tags/v0.9.4.tar.gz"
  sha256 "0b9ceb9adb19b5599bac730246b725fd1ab7daaaa7806103c34cc3219a760205"
  license "MIT"
  revision 2
  head "https://github.com/MiniMax-AI/minimax-code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bd30b577ed86d832d8b3b8103e966ceb7159d8e000b98202d0d40909e237e882"
    sha256 cellar: :any, arm64_tahoe:   "99d82258a11f6a414fbd53ea045123234b33e0632b684a84df2c8ebfdba9e1c7"
    sha256 cellar: :any, arm64_sequoia: "6e53c2cfb1dde69dc0543cb2889235899af788af56877f1aace5aa64bbbbaf9c"
    sha256 cellar: :any, arm64_linux:   "8bd5fc67efb25e74b208c10cb563f402cd56110566e5500806d0426b611bd214"
    sha256 cellar: :any, x86_64_linux:  "4fc3b0e6cd21253adc3d9de2c936c5de4ff3edc0ce30602af1e3906e5a9972a0"
  end

  depends_on "bun" => :build
  depends_on "openjdk" => :build
  depends_on "pkgconf" => :build
  depends_on "pnpm" => :build
  depends_on "python@3.14" => :build
  depends_on "node"
  depends_on "ripgrep"

  on_linux do
    depends_on "libseccomp"
  end

  # Upstream's separately versioned mcode-tools JS dependency has no original source in this repo.
  # The primary CLI is built below; retain this integrity-checked dependency and its notices.
  resource "mcode-tools-javascript" do
    url "https://registry.npmjs.org/@minimax-ai/code/-/code-0.3.11.tgz"
    sha256 "d2e160be6081dd69b48da661bc6f9a6e049d258cbd0b3121ef1185d7ece52662"
  end

  # The npm package of saxes, which is compiled into the bundle, lacks its license text.
  resource "saxes-license" do
    url "https://raw.githubusercontent.com/lddubeau/saxes/v6.0.0/LICENSE"
    sha256 "0fac2374380621b22e6b50451057721a9c52935b02d16d106a9f04897f061d0e"
  end

  deny_network_access!

  def fetch
    system "pnpm", "install", "--frozen-lockfile", "--ignore-scripts",
           "--config.manage-package-manager-versions=false", "--config.package-manager-strict=false"
  end

  def install
    bun = formula_opt_bin("bun")/"bun"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    ENV["npm_config_build_from_source"] = "true"
    ENV["JAVA_HOME"] = formula_opt_prefix("openjdk")/"libexec/openjdk.jdk/Contents/Home" if OS.mac?
    ENV["JAVA_HOME"] = formula_opt_prefix("openjdk")/"libexec" if OS.linux?
    # Compile the native addon explicitly, without download/install-script fallbacks.
    node_gyp = formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js"
    cd "node_modules/better-sqlite3" do
      inreplace "binding.gyp", "c++17", "c++20" if File.read("binding.gyp").include?("c++17")
      system formula_opt_bin("node")/"node", node_gyp, "rebuild", "--release",
             "--nodedir=#{formula_opt_prefix("node")}", "--jobs=#{ENV.make_jobs}"
    end

    platform = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    host = "#{platform}-#{arch}"
    rm_r buildpath.glob("packages/tui/native/*/prebuilds/*")
    rm_r buildpath.glob("third_party/pi-mono/packages/tui/native/*/prebuilds/*")
    if OS.mac?
      native = buildpath/"packages/tui/native/darwin/prebuilds/#{host}"
      native.mkpath
      system ENV.cc, "-O2", "-bundle", "-undefined", "dynamic_lookup", "-framework", "CoreGraphics",
             "third_party/pi-mono/packages/tui/native/darwin/src/darwin-modifiers.c",
             "-o", native/"darwin-modifiers.node"
    end
    # Windows helpers are not part of the macOS/Linux runtime closure.
    rm_r buildpath.glob("third_party/sandbox-runtime/vendor/srt-win/{arm64,x64}")
    rm_r buildpath.glob("third_party/sandbox-runtime/vendor/seccomp/{arm64,x64}")
    if OS.linux?
      # Homebrew supplies libseccomp and libc dynamically, not static glibc archives.
      inreplace "third_party/sandbox-runtime/vendor/seccomp/build.ts", "'-static', ", ""
      system bun, "third_party/sandbox-runtime/vendor/seccomp/build.ts"
    end
    system bun, "third_party/sandbox-runtime/vendor/java-proxy-agent/build.ts"
    (buildpath/".cache/artifacts").mkpath
    cp resource("mcode-tools-javascript").cached_download, buildpath/".cache/artifacts/code-0.3.11.tgz"
    system "node", "scripts/build.mjs"

    libexec.install "dist", "LICENSE", "NOTICE", "THIRD_PARTY_NOTICES.md"

    # Like upstream's release, ship only the modules that stay outside the bundle and their dependencies.
    # prebuild-install only downloads binaries at install time.
    modules = libexec/"dist/node_modules"
    external = %w[better-sqlite3 @mariozechner/clipboard @vscode/ripgrep @larksuiteoapi/node-sdk]
    external.each do |name|
      odie "Missing runtime dependency: #{name}" unless (buildpath/"node_modules"/name).directory?
    end
    until external.empty?
      name = external.shift
      source = buildpath/"node_modules"/name
      next if name == "prebuild-install" || name.end_with?("-musl")
      next if (modules/name).exist? || !source.directory?

      (modules/name).dirname.mkpath
      cp_r source, modules/name
      [source, *source.glob("node_modules/{[!@]*,@*/*}")].each do |package|
        manifest = JSON.parse((package/"package.json").read)
        external += manifest.fetch("dependencies", {}).keys + manifest.fetch("optionalDependencies", {}).keys
      end
    end

    # @vscode/ripgrep runs the program in its platform package.
    rg = modules/"@vscode/ripgrep-#{host}/bin/rg"
    rm rg
    ln_s formula_opt_bin("ripgrep")/"rg", rg

    # Keep the license texts of the packages that are compiled into the bundle.
    metafile = libexec/"dist/metafile.json"
    bundled = JSON.parse(metafile.read).fetch("inputs").keys.filter_map do |path|
      path[%r{.*node_modules/(?:@[^/]+/)?[^/]+}]
    end
    bundled.uniq.each do |package|
      # Match names in any case; `glob` is case-sensitive on Linux. Some packages have the text in the README only.
      files = (buildpath/package).children.select(&:file?)
      texts = files.select { |file| file.basename.to_s.match?(/\A(licen[cs]e|copying|notice)/i) }
      texts = files.select { |file| file.basename.to_s.match?(/\Areadme/i) } if texts.empty?
      odie "Missing license text: #{package}" if texts.empty?
      (libexec/"licenses"/package.delete_prefix("node_modules/").tr("/", "+")).install texts
    end
    resource("saxes-license").stage { (libexec/"licenses/saxes").install "LICENSE" }
    rm metafile
    %w[pi-mono sandbox-runtime].each do |name|
      (libexec/"licenses"/name).install "third_party/#{name}/LICENSE"
    end
    %w[agent-core local-runtime-v2 tui].each do |name|
      (libexec/"licenses"/name).install "packages/#{name}/THIRD_PARTY_NOTICES.md"
    end
    (libexec/"licenses").install "release/dependency-licenses.json"

    { "mcode" => "cli.js", "mcode-tools" => "mcode-tools.js" }.each do |command, entrypoint|
      (bin/command).write <<~SH
        #!/bin/bash
        exec "#{formula_opt_bin("node")}/node" "#{libexec}/dist/#{entrypoint}" "$@"
      SH
      chmod 0755, bin/command
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcode --version")
    ENV.delete "HOMEBREW_MCODE_MISSING_KEY"
    output = shell_output("#{bin}/mcode provider add --name Homebrew --base-url http://127.0.0.1:1 " \
                          "--model brew --api-key-env HOMEBREW_MCODE_MISSING_KEY 2>&1", 1)
    assert_match "Provider API key is missing. Set HOMEBREW_MCODE_MISSING_KEY", output
    assert_path_exists bin/"mcode-tools"

    # mcode gets the path of ripgrep from this module.
    ripgrep = libexec/"dist/node_modules/@vscode/ripgrep"
    rg = shell_output("#{formula_opt_bin("node")}/node --print 'require(\"#{ripgrep}\").rgPath'").chomp
    assert_equal (formula_opt_bin("ripgrep")/"rg").realpath.to_s, rg
  end
end
