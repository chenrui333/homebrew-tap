class BbApp < Formula
  desc "CLI, local server and host daemon for the bb coding-agent workspace"
  homepage "https://getbb.app"
  url "https://registry.npmjs.org/bb-app/-/bb-app-0.52.0.tgz"
  sha256 "7eb9b582e41abbfb28dc283b416ad5ad691a006049b4bce5c789237c08fb7005"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "30c69fdd572e719133cb23a075c02de5c4ec958f719cc720de3fe1be2e35cafb"
    sha256               arm64_tahoe:   "1c595f118169e73452cb462c680fd7f4c7ebb5ed066d171c9fac33f48c3c0420"
    sha256               arm64_sequoia: "8a67a36d7c93670f3a7cac65889e0539d142cadf12782c3e2bab7af3bc03a06a"
    sha256 cellar: :any, arm64_linux:   "0d8269795d4ac21802582431862908e4c8839a0b1d5aa8d72bafee6623681547"
    sha256 cellar: :any, x86_64_linux:  "103f1a456c81e04e01a265b03491cdc19bd19fa74c9e44d52597bded7591f302"
  end

  head do
    url "https://github.com/get-bb/bb.git", branch: "main"
    depends_on "pnpm" => :build
  end

  depends_on "python@3.14" => :build
  depends_on "libuv"
  depends_on "node@22"

  resource "bare-compat-napi" do
    url "https://registry.npmjs.org/bare-compat-napi/-/bare-compat-napi-1.3.8.tgz"
    sha256 "f295dfcf147e1341bd098bb9d77f7f5f1d6bd871129415b666022b9e115d381f"
  end

  # Build tools acquire source dependencies; the test serves a loopback fixture.
  allow_network_access! [:build, :test]

  def install
    ENV.prepend_path "PATH", formula_opt_bin("node@22")
    ENV["npm_config_build_from_source"] = "true"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node@22")
    ENV["PYTHON"] = formula_opt_bin("python@3.14")/"python3.14"
    if build.head?
      ENV["ELECTRON_SKIP_BINARY_DOWNLOAD"] = "1"
      ENV["PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD"] = "1"
      system formula_opt_bin("pnpm")/"pnpm", "install", "--frozen-lockfile", "--ignore-scripts"
      system formula_opt_bin("pnpm")/"pnpm", "run", "bb-app:prepare"
    end
    package_dir = if build.head?
      buildpath/"packages/bb-app"
    else
      buildpath
    end
    cd package_dir do
      package = JSON.parse(Pathname("package.json").read)
      package.delete("devDependencies")
      Pathname("package.json").atomic_write(JSON.generate(package))
      system "npm", "install", *std_npm_args
    end
    app = libexec/"lib/node_modules/bb-app"
    cd app do
      %w[@parcel/watcher better-sqlite3 node-pty].each do |name|
        cd app/"node_modules/#{name}" do
          args = ["rebuild"]
          # better-sqlite3's documented build script overrides its prebuild-only default.
          args << "--force_build=1" if name == "better-sqlite3"
          system formula_opt_bin("node@22")/"node",
                 formula_opt_lib("node@22")/"node_modules/npm/node_modules/node-gyp/bin/node-gyp.js", *args
        end
      end
      fs = app/"node_modules/fs-native-extensions"
      resource("bare-compat-napi").stage do
        compat = Pathname.pwd
        cd fs do
          rm_r "prebuilds"
          os = OS.mac? ? "darwin" : "linux"
          arch = Hardware::CPU.arm? ? "arm64" : "x64"
          output = fs/"prebuilds/#{os}-#{arch}/fs-native-extensions.node"
          output.dirname.mkpath
          flags = OS.mac? ? %w[-bundle -undefined dynamic_lookup] : %w[-shared -fPIC]
          source = OS.mac? ? "src/apple.c" : "src/linux.c"
          system ENV.cc, *flags, "-DNAPI_VERSION=9", "-I#{compat}/include",
                 "-I#{formula_opt_include("node@22")}/node", "-I#{formula_opt_include("libuv")}",
                 "binding.c", "src/shared.c", "src/posix.c", source,
                 "-L#{formula_opt_lib("libuv")}", "-luv", "-o", output
        end
      end
      (app/"node_modules/@parcel").glob("watcher-*").each { |p| rm_r p }
      %w[better-sqlite3 node-pty].each do |name|
        prebuilds = app/"node_modules/#{name}/prebuilds"
        rm_r prebuilds if prebuilds.exist?
      end
    end
    %w[bb bb-app bb-server bb-host-daemon].each do |name|
      (bin/name).write <<~SH
        #!/bin/bash
        exec "#{formula_opt_bin("node@22")}/node" "#{app}/dist/#{name}.js" "$@"
      SH
      chmod 0755, bin/name
    end
  end

  def caveats
    <<~EOS
      This installs bb's standalone CLI, web server and host daemon, not the desktop app.
      Run bb-app start for the complete local stack. Provider CLIs and credentials
      remain user-managed. Node 22 avoids upstream's Node 24 worker-shutdown issue.
    EOS
  end

  service do
    run [opt_bin/"bb-app", "--no-in-app-updates", "start"]
    log_path var/"log/bb-app.log"
    error_log_path var/"log/bb-app.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bb --version")
    ENV["BB_TELEMETRY"] = "false"
    port = free_port
    pid = spawn bin/"bb-server", "--data-dir", testpath/"data", "--server-bind-host", "127.0.0.1",
                "--server-port", port.to_s, out: (testpath/"server.log").to_s, err: (testpath/"server.log").to_s
    begin
      sleep 1
      health = shell_output("curl --silent --show-error --retry 30 --retry-connrefused --retry-delay 1 " \
                            "http://127.0.0.1:#{port}/health")
      assert_match "ok", health
      assert_match "<html", shell_output("curl --silent --show-error http://127.0.0.1:#{port}/")
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
