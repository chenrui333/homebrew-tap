class BbApp < Formula
  desc "CLI, local server and host daemon for the bb coding-agent workspace"
  homepage "https://getbb.app"
  url "https://registry.npmjs.org/bb-app/-/bb-app-0.52.1.tgz"
  sha256 "dd2c2aae56976ac6829f5027a0e18b14e368a9b7d14bcb1fd819818c3e2a133b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "698cb4d52be142b6787aa14b9fd9e6b8c7017171d302250314f707ac957c80a3"
    sha256               arm64_tahoe:   "593d3dd881c3b499ec3158167c5516e33f0e3112a36a69d523387e358e1bd6f6"
    sha256               arm64_sequoia: "46447fd8a1531f84bc9e539ae1d41656265049f8974082d4830c6069385fd0a2"
    sha256 cellar: :any, arm64_linux:   "55e3318e2b6be73d3fd6d0980a241f20f081fa6f32c79d683420b5007659bd4f"
    sha256 cellar: :any, x86_64_linux:  "d206c758b0de09fb1e170d9542abda5468b2158b7feeeecbf96de674e5a0b4c8"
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
