class MoeNim < Formula
  desc "Vim-like terminal text editor written in Nim"
  homepage "https://github.com/fox0430/moe"
  url "https://github.com/fox0430/moe/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "8d7854c69790daa01f09b84da62ee20c0981fba2cd55a1ce9d9540dd91a62163"
  license "GPL-3.0-or-later"
  head "https://github.com/fox0430/moe.git", branch: "develop"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cb4bb0f072628d3f795392d6494369e10634836b23d137cf71327490f70627aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "115d32c6e9215e2d188408625a1af4eb10849da41ac88b1eb4d09cbf6d1ba7da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "13f1f5a8f90bddcc827bc3ab539fb54b41f082491b1d1c7bd97c9b233727d7d7"
    sha256 cellar: :any,                 arm64_linux:   "067ed037db3cba6feed6f780836c5a40085051414f8f0f5cb63adb32209642d5"
    sha256 cellar: :any,                 x86_64_linux:  "2bdf7f140a118386a767c218f41564fa98e176c2e8923a051b1156ee160020df"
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
