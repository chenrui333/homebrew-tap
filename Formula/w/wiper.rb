class Wiper < Formula
  desc "Disk usage analyzer and cleanup TUI"
  homepage "https://github.com/ikebastuz/wiper"
  url "https://github.com/ikebastuz/wiper/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "3b2476ca224b90746aa788e679ec061cf3cfff67db3c3fbcd806bd58da38504c"
  license "MIT"
  head "https://github.com/ikebastuz/wiper.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "53d69076898b92973c11336663d95634ded6fdb8ba1d58de9ca7661506aa42f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "53aab377f0712d67f6d189217409c082e396218ac3e33558472124815fad483d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a2f35d95351b619d4b4a3bc41cbf140b8eb8e971f652906f280e8cd563f7f5b1"
    sha256 cellar: :any,                 arm64_linux:   "cfdce66fa991c6848fa8700861ef00745abbdbc0ac33f9c5c4f5b17699726eb4"
    sha256 cellar: :any,                 x86_64_linux:  "8e2e68bc2f00d62863fe6c17d5753409d44b02a99996d1d0474721f34a780c7c"
  end

  depends_on "rust" => :build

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

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"data").mkpath
    (testpath/"data/homebrew.txt").write "brew"
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/wiper data") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("homebrew.txt")
        w.write "q"
        loop { output << r.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # macOS cannot reap a killed child while its PTY output is unread.
      r.close
      w.close
      Process.wait(pid)
    end

    assert_match "homebrew.txt", output
    refute_match "panicked", output
  end
end
