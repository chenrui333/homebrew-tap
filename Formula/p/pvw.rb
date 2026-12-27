class Pvw < Formula
  desc "Terminal UI for viewing open ports and their processes"
  homepage "https://github.com/allyring/pvw"
  url "https://github.com/allyring/pvw/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "05f979d56d6a3f4bdd7182573b599aa82938058a6b1fe904c54dc0da86b4a38b"
  license "GPL-3.0-only"
  head "https://github.com/allyring/pvw.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "007535c67379087123dba9f04d42a1a0f951ef17dff88f8d833fb60015217fa1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d3e67c3c5819d4154ba1bda17668dcf7ec379782027fa6e3801900d42f971e41"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d3e67c3c5819d4154ba1bda17668dcf7ec379782027fa6e3801900d42f971e41"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "58146f5a4b6836f677672549fb459314bab750d469cb9f34b249ebf22a6c9464"
    sha256 cellar: :any,                 x86_64_linux:  "a7ee7e55577f8f92102f8aaf1bca45a2d1f0455a54b6f15d4cbf34b9fe7400eb"
  end

  depends_on "go" => :build

  uses_from_macos "lsof"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    assert_match "Neither IPv4 or IPv6 connections have been allowed",
                 shell_output("#{bin}/pvw --ipv4=false --ipv6=false", 1)

    # Feed fixed lsof output so the test does not depend on open ports.
    (testpath/"lsof").write <<~SH
      #!/bin/sh
      printf '%s\\n' p4242 cbrewd Lbrew f3 tIPv4 PTCP n127.0.0.1:18080 TST=LISTEN
    SH
    chmod 0755, testpath/"lsof"
    ENV.prepend_path "PATH", testpath

    output = +""
    PTY.spawn({ "TERM" => "screen-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/pvw --show-process-name") do |reader, writer, pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("LISTEN")
        writer.write "q"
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
      reader.close
      writer.close
      Process.wait(pid)
    end
    assert_match "4242", output
    assert_match "brewd", output
    assert_match "18080", output
  end
end
