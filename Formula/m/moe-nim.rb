class MoeNim < Formula
  desc "Vim-like terminal text editor written in Nim"
  homepage "https://github.com/fox0430/moe"
  url "https://github.com/fox0430/moe/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "8d7854c69790daa01f09b84da62ee20c0981fba2cd55a1ce9d9540dd91a62163"
  license "GPL-3.0-or-later"
  head "https://github.com/fox0430/moe.git", branch: "develop"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2bccbace0005f8af0882abe206586792ceec79836462a2249026028fbf0b4f3c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e792d59d80655c4f7689b14a6b3b413813ed548b8a3fe0ef7b7d786f8ac67f21"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7dfaa50c40ee90b9ea27b60af4cbabc263b67e681232bae0b7763ce3e7aee331"
    sha256 cellar: :any,                 arm64_linux:   "1d549288aed4e0ac28829a936c13199194dcff2dbe6f2c0f90571b0c6959fc13"
    sha256 cellar: :any,                 x86_64_linux:  "ca27eb328bde49575da944b8cb9432f73557bf49662fe8645ee53e34841b24b6"
  end

  depends_on "nim" => :build

  conflicts_with "moe", because: "both install `moe` binaries"

  deny_network_access!

  def fetch
    # The lock file pins a Nim version, but the locked packages also build with Homebrew's.
    system "nimble", "install", "--depsOnly", "-y", "--useSystemNim"
  end

  def install
    system "nimble", "build", "-y", "-d:release", "--verbose", "--useSystemNim"
    bin.install "moe"
    pkgshare.install "example"
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/moe --version")

    # Edit a file in a terminal, save it and quit.
    (testpath/"hello.txt").write "Hello World\n"
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 80 rows 24; exec #{bin}/moe '+%s/World/Homebrew/' +wq hello.txt") do |reader, writer, pid|
      Timeout.timeout(30) { loop { reader.readpartial(4096) } }
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      reader.close
      writer.close
      Process.wait(pid)
    end
    assert_equal "Hello Homebrew\n", (testpath/"hello.txt").read
  end
end
