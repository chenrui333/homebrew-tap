class Heretek < Formula
  desc "TUI dashboard for GDB"
  homepage "https://github.com/wcampbell0x2a/heretek"
  url "https://github.com/wcampbell0x2a/heretek/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "f194143ed0cab01478264554189931f660a59919f01105570840eb1a264ba386"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/wcampbell0x2a/heretek.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "04b89714cd08389bf9579bb35a0694bb6072d893d6087bf84ac63570ac3894a5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7969ef589722ee90459a278e7fb65fe3d799dd14f2de1507346f023973d5c039"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b65a135cff36626c7eae53449bd8a129bb03d4abf040e0220e7d9da62c5d0af6"
    sha256 cellar: :any,                 arm64_linux:   "3b35c76db96ee00665309775674ce2b496f0d8b4f9f8ddb86081ff7c868dd05c"
    sha256 cellar: :any,                 x86_64_linux:  "46d48440f5503637af3d8ab40c221ab7db21c0985b7b3dd630da49c1a848fad5"
  end

  depends_on "rust" => :build
  depends_on "gdb"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/heretek --version")

    output = shell_output("#{bin}/heretek --cmds missing.gdb 2>&1", 1)
    assert_match "Filepath for --cmds does not exist: `missing.gdb`", output

    result = testpath/"result.txt"
    (testpath/"commands.gdb").write "shell echo homebrew > #{result}\n"
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/heretek --cmds commands.gdb") do |r, w, pid|
      Timeout.timeout(60) { sleep 1 until result.exist? && !result.empty? }
    ensure
      Process.kill("KILL", pid)
      # Unread output blocks reaping on macOS until both ends are closed.
      r.close
      w.close
      Process.wait(pid)
    end
    assert_equal "homebrew\n", result.read
  end
end
