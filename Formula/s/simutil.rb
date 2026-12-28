class Simutil < Formula
  desc "Manage mobile simulators and devices"
  homepage "https://github.com/dungngminh/simutil"
  url "https://github.com/dungngminh/simutil/archive/refs/tags/cli-v1.3.1.tar.gz"
  sha256 "e8e9c0ea0a1e7c5ce18d157616d2162d7fc02bae2ff0c216b971b3bd7472d28e"
  license all_of: [
    "MIT",
    "BSD-3-Clause", # bundled dartaotruntime
  ]
  revision 1
  head "https://github.com/dungngminh/simutil.git", branch: "main"

  # Upstream tags each component; the CLI uses `cli-v*` since 1.2.0.
  livecheck do
    url :stable
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2d54ee4bbb59581fa70b60b1db820f6a5ffd6ab038c4c4d6531e4e4e4272b7ac"
    sha256                               arm64_tahoe:   "f8658f4f4447aa08762ebaaa2c6c310de5ad15775c83b07fe8c021a96a345925"
    sha256                               arm64_sequoia: "05cdf27e9701d90a01c753d22c762d54d6c76f686790a6523d3fbb796ff8c8f8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1021d81a4cf49a300ec75e94193c26f532761ec386c62ef0b6254276370f1e85"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "520da66c3d9f150e3e4c5a8d63f64743779b8e735c27dd3c8ff78b22d384497b"
  end

  depends_on "dart-sdk" => :build

  deny_network_access!

  def fetch
    # These workspace members need the Flutter SDK and are not part of the CLI. Without them pub has to
    # prune the lockfile, so `--enforce-lockfile` cannot be used; the remaining versions stay locked.
    inreplace "pubspec.yaml", "  - packages/simutil_h264\n  - app\n", ""
    with_env(PUB_CACHE: HOMEBREW_CACHE/"simutil--pub") do
      system "dart", "pub", "get"
    end
  end

  def install
    # On Linux the interface restarts itself as a bare executable; here that is the runtime, which needs the snapshot.
    inreplace "packages/simutil/lib/src/tui/terminal/tui_supervisor.dart",
              "return ('/proc/self/exe', const []);", "return ('/proc/self/exe', [script]);"
    # The bundled runtime makes simutil recognise Homebrew; point its upgrade command at this tap.
    inreplace "packages/simutil_shared/lib/src/update_checker.dart",
              "brew upgrade dungngminh/simutil/simutil", "brew upgrade chenrui333/tap/simutil"

    libexec.mkpath
    with_env(PUB_CACHE: HOMEBREW_CACHE/"simutil--pub") do
      system "dart", "compile", "aot-snapshot", "packages/simutil/bin/simutil.dart", "-o", libexec/"simutil.aot"
    end
    # A snapshot only runs on the exact Dart version that built it, so ship that runtime with it.
    cp formula_opt_libexec("dart-sdk")/"bin/dartaotruntime", libexec
    cp formula_opt_prefix("dart-sdk")/"LICENSE", libexec/"LICENSE.dartaotruntime"
    (bin/"simutil").write <<~SH
      #!/bin/bash
      exec "#{libexec}/dartaotruntime" "#{libexec}/simutil.aot" "$@"
    SH
    chmod 0755, bin/"simutil"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/simutil version")
    output = shell_output("#{bin}/simutil invalid-command 2>&1", 64)
    assert_match 'Could not find a command named "invalid-command"', output

    require "pty"
    require "timeout"
    screen = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/simutil") do |r, w, pid|
      Timeout.timeout(30) do
        screen << r.readpartial(4096) until screen.include?("SimUtil v#{version}")
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("TERM", pid)
      rescue Errno::ESRCH
        nil
      end
      r.close
      w.close
    end
    assert_match "SimUtil v#{version}", screen
  end
end
