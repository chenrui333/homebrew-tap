class Bt < Formula
  desc "Interactive tree view for browsing and managing files"
  homepage "https://github.com/LeperGnome/bt"
  url "https://github.com/LeperGnome/bt/archive/refs/tags/v1.3.1.tar.gz"
  sha256 "345323961e62e89c33200f2f0f7fae6b5ad3aea5d7c29acd1a2195f1b7c88c92"
  license "MIT"
  head "https://github.com/LeperGnome/bt.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d5ebabe89864ae4cbbfa5ef0df4786892b28bbe9aa05c87d4f1db996142af1c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "de2e395370519231988493cc5b8e1e7e8a5859e164b282cd7df3ecdd6c14606b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "de2e395370519231988493cc5b8e1e7e8a5859e164b282cd7df3ecdd6c14606b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5f11e1a2e98ae0c4856677114afd877a87364844744a4a8c00a006bfcafef114"
    sha256 cellar: :any,                 x86_64_linux:  "f027d7cef8d7bd2c47a0adc45d20e21dc311054bb20927b328f7e61ea654eb0d"
  end

  depends_on "go" => :build

  conflicts_with "bootterm", because: "both install `bt` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/bt"
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    assert_match "Invalid configuration values provided", shell_output("#{bin}/bt --preview_ratio 2 2>&1", 1)

    (testpath/"files/notes.txt").write "hello"
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/bt #{testpath}/files") do |reader, writer, pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("notes.txt")
        writer.write "r"
        output << reader.readpartial(4096) until output.include?("renaming")
        writer.write ".bak\r"
        sleep 0.1 until (testpath/"files/notes.txt.bak").exist?
        writer.write "q"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      Process.kill("TERM", pid)
      reader.close
      writer.close
      Process.wait(pid)
    end
    assert_equal "hello", (testpath/"files/notes.txt.bak").read
    refute_path_exists testpath/"files/notes.txt"
  end
end
