class Sou < Formula
  desc "Terminal interface for exploring container image layers"
  homepage "https://github.com/knqyf263/sou"
  url "https://github.com/knqyf263/sou/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "ddbf687eb45fd880daf5feeec9a663fd988ce22360d77beb045af0192e5d9bee"
  license "Apache-2.0"
  head "https://github.com/knqyf263/sou.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ad9a27a1cc5733800cc13f5bdb6edd7908c98d38dea119c952f9c37ac4d90597"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bad8d98e2feac0162793dea875485720c4e5260869864c678a592cab2a09b1fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bad8d98e2feac0162793dea875485720c4e5260869864c678a592cab2a09b1fb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e3524e38d09a4ced33e4db2a84a6032d3de5de860dccf296934092e9f4f792d5"
    sha256 cellar: :any,                 x86_64_linux:  "7e8b2df9190b6154016b6e8f00261d3fb90f51364b4a715c19143791396b5b76"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/sou --version")
    assert_match "usage: sou <image-name>", shell_output("#{bin}/sou 2>&1", 1)

    # Without a Docker daemon, sou reports the failed pull from a closed local port.
    env = { "TERM" => "xterm-256color", "DOCKER_HOST" => "unix://#{testpath}/docker.sock" }
    output = +""
    PTY.spawn(env, "/bin/sh", "-c",
              "stty cols 160 rows 40; exec #{bin}/sou 127.0.0.1:1/brewtest:latest") do |reader, writer, pid|
      Timeout.timeout(60) do
        output << reader.readpartial(4096) until output.include?("failed to pull image")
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
    assert_match "failed to pull image", output
    refute_match "panic", output
  end
end
