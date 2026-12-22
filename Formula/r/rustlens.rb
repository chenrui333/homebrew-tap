class Rustlens < Formula
  desc "Blazing-fast Rust code inspector for the terminal"
  homepage "https://github.com/yashksaini-coder/Rustlens"
  url "https://github.com/yashksaini-coder/Rustlens/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "f763b0c35a2ee13f296f7c4eeb4ffa31074bde25c89249dc4c9f575a70bd178f"
  license "MIT"
  head "https://github.com/yashksaini-coder/Rustlens.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d118d417e238e1b26dc040c566178651db575abd548336b6e7018cc9c330a8e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4e7a5715039112a61a63eb4172782d3d058e728e994aee9ef4940a5e0239e000"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d5b960bce3d59c28365a9b04740b02f43252faa4032d1cf5a43e805e9ef80a64"
    sha256 cellar: :any,                 arm64_linux:   "4eb6db2f91bd1d439d3ac9de2bab1109fd433f844f7853f07329bd7f550ba637"
    sha256 cellar: :any,                 x86_64_linux:  "4d44c8200d5f19626525785bb94b4df71e8d1da078b96cc76d319e60898a5712"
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
