class Openspecui < Formula
  desc "Visual interface for OpenSpec spec-driven development"
  homepage "https://github.com/jixoai/openspecui"
  url "https://github.com/jixoai/openspecui/archive/refs/tags/openspecui%4024.0.1.tar.gz"
  sha256 "4ce43b67c2bd10f1308a51dfb828456fe742846b74ee308e954b33cbdf915d33"
  license "MIT"
  head "https://github.com/jixoai/openspecui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9a8251a7ba5f5ec4133530a5638c0dc6f9246f427ed06526bc5f2f6172b4e910"
    sha256 cellar: :any, arm64_tahoe:   "852249a22a48f9e5b5aca12611a868257120de446f967a88e3a2693dd8fe3bb0"
    sha256 cellar: :any, arm64_sequoia: "dcdf13f95ae5d6a4b98ebf3b15b3314c953c95c8421b534bcf3c622b9af3fa96"
    sha256 cellar: :any, arm64_linux:   "6cc5c46e08084c42691dd35b41a605db84dd02083b3a0cb5168d6b6285876bd7"
    sha256 cellar: :any, x86_64_linux:  "03b5ced12164b929801c7edfa8ba26b624d55fba074ec0395bbb5e19e0079651"
  end

  depends_on "bun" => :build
  depends_on "pkgconf" => :build
  depends_on "pnpm" => :build
  depends_on "python@3.14" => :build
  depends_on "rust" => :build
  depends_on "node"
  depends_on "openspec"

  resource "opentray" do
    # Source revision from the npm 0.18.0 SLSA provenance attestation.
    url "https://github.com/jixoai/opentray/archive/ed5c6d411b9915563797d894e8203c76a2b345f0.tar.gz"
    sha256 "494c919a6e3a519b467e21254042888a12580eb8ee1dd16fa0627c57994b45ae"
  end

  resource "node-pty" do
    url "https://github.com/lydell/node-pty/archive/refs/tags/v1.1.0.tar.gz"
    sha256 "217d16ccbe7e544dd18ad95e24fb8eba0f9cf1d208a50c0c764b3af222467e2a"
  end

  # Build tools acquire source dependencies; CLI configuration validation stays offline.
  allow_network_access! :build

  def install
    ENV["npm_config_build_from_source"] = "true"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    ENV["PYTHON"] = formula_opt_bin("python@3.14")/"python3.14"
    system "pnpm", "install", "--frozen-lockfile", "--ignore-scripts"
    # Both published entrypoints resolve native bindings from their installed production closure.
    inreplace "packages/cli/tsdown.config.ts", "external: [/^node:/],",
              "external: [/^node:/, '@huggingface/transformers', ...CLI_NATIVE_RUNTIME_DEPENDENCIES],"
    system "pnpm", "run", "build:deps"
    system "pnpm", "run", "build:packages"
    system "pnpm", "run", "build:cli"
    # Use upstream's published dist/web/app boundary, not development tools or optional translator binaries.
    system "pnpm", "--filter", "openspecui", "deploy", "--legacy", "--prod", "--ignore-scripts",
           "--config.auto-install-peers=false", "--config.allow-unused-patches=true", buildpath/"runtime"
    libexec.install (buildpath/"runtime").children

    # Compile the installed native closure, so deployment cannot restore producer prebuilds.
    %w[better-sqlite3 @parcel/watcher].each do |name|
      cd (libexec/"node_modules/#{name}").realpath do
        system formula_opt_bin("node")/"node",
               formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js",
               "rebuild", "--verbose"
      end
    end
    platform_os = OS.mac? ? "darwin" : "linux"
    platform_arch = Hardware::CPU.arm? ? "arm64" : "x64"
    platform = "#{platform_os}-#{platform_arch}"
    pty_root = libexec.glob("node_modules/.pnpm/@lydell+node-pty-#{platform}@1.1.0*").fetch(0)
    pty_package = pty_root/"node_modules/@lydell/node-pty-#{platform}"
    resource("node-pty").stage do
      package = JSON.parse(Pathname("package.json").read)
      package.delete("devDependencies")
      package["dependencies"] = { "node-addon-api" => "7.1.0" }
      Pathname("package.json").atomic_write(JSON.generate(package))
      system "npm", "install", *std_npm_args(prefix: false), "--package-lock=false"
      system "node", formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js",
             "rebuild"
      pty_package.install "build/Release/pty.node"
      pty_package.install "build/Release/spawn-helper" if OS.mac?
    end
    resource("opentray").stage do
      system "cargo", "install", *std_cargo_args(path: "crates/opentray-bin", root: libexec/"native")
      tray_root = libexec.glob("node_modules/.pnpm/@opentray+#{platform}@0.18.0*").fetch(0)
      tray_package = tray_root/"node_modules/@opentray/#{platform}"
      cp libexec/"native/bin/opentray", tray_package/"bin/opentray"
      if OS.mac?
        system "cargo", "build", "--lib", "--release", "--locked", "--manifest-path",
               "crates/opentray-ext-webview/Cargo.toml"
        ext_root = libexec.glob("node_modules/.pnpm/@opentray+ext-webview-#{platform}@0.18.0*").fetch(0)
        extension = ext_root/"node_modules/@opentray/ext-webview-#{platform}"
        cp "target/release/libopentray_ext_webview.dylib", extension/"lib/libopentray_ext_webview.dylib"
      end
    end
    # Parcel's supported local-build loader must use watcher.node compiled above, not its optional prebuild.
    libexec.glob("node_modules/.pnpm/@parcel+watcher-*").each { |path| rm_r path }
    libexec.find { |path| path.unlink if path.symlink? && !path.exist? }
    (bin/"openspecui").write <<~SH
      #!/bin/bash
      export PATH="#{formula_opt_bin("openspec")}:$PATH"
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/dist/cli.mjs" "$@"
    SH
    chmod 0755, bin/"openspecui"
  end

  def caveats
    <<~EOS
      Local translation models and heavyweight translation runtimes are optional
      upstream features and are acquired only when requested in the settings UI.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/openspecui --version")
    # macOS's standard Homebrew sandbox denies native recursive filesystem watchers.
    # Reject invalid listen configuration before watchers or a network listener can start.
    shell_output("#{bin}/openspecui --port=-1 2>&1", 1)
  end
end
