class Rustlens < Formula
  desc "Blazing-fast Rust code inspector for the terminal"
  homepage "https://github.com/yashksaini-coder/Rustlens"
  url "https://github.com/yashksaini-coder/Rustlens/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "f763b0c35a2ee13f296f7c4eeb4ffa31074bde25c89249dc4c9f575a70bd178f"
  license "MIT"
  head "https://github.com/yashksaini-coder/Rustlens.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "93077aa0b6e4b13deec6a0b92c3f00b41146da2d5b24b157bfeed91f53b086c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8ebc96829c32ece7c100fd7bc037bc6348c79a0bc5754455bf2e2ad4983eed17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ec631ad2e50a2a896a9c886cf18a08821ceb682f47a6d749724a15793f3b2a17"
    sha256 cellar: :any,                 arm64_linux:   "8cb59aa1ff2f5b7659840a7f5cd241e2a811f6f0af0b8db48ad827722fa816b8"
    sha256 cellar: :any,                 x86_64_linux:  "ddf40194bc0dea6c26bcdfec1d120a4d5b0c2eba29c519eaec442e9df9ead1aa"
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
    (testpath/"probe/src").mkpath
    (testpath/"probe/src/lib.rs").write "pub struct HomebrewProbe;\n"

    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/rustlens probe") do |reader, writer, pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("HomebrewProbe")
        writer.write "\e"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      begin
        Process.wait(pid)
      rescue Errno::ECHILD
        nil
      end
    end
    assert_includes output, "HomebrewProbe"
  end
end
