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
    manifest_sha256 "a3218bdd88114dec8ff73726295916ac364a3be1240cc0703b8e72f880354b0b"
    sha256               arm64_tahoe:   "0d42b558204d090b5311c110917e7ba56c3587ce8d560effc38e0fa8caf70b93"
    sha256               arm64_sequoia: "6636b7cee4213c73bc22e7d2b2f3678d805b5d4d778fc89d65ff8185a6419021"
    sha256 cellar: :any, arm64_linux:   "8b2af222a8a1b103b401cb69e284570ef253717a9aff2a3c80e849cd5d5a129b"
    sha256 cellar: :any, x86_64_linux:  "51dc0a34bdeede6a7ef5c68ba989d963bccc1c7abdb37cd16db187b6147df16d"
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
