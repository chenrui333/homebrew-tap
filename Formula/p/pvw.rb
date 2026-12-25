class Pvw < Formula
  desc "Terminal UI for viewing open ports and their processes"
  homepage "https://github.com/allyring/pvw"
  url "https://github.com/allyring/pvw/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "05f979d56d6a3f4bdd7182573b599aa82938058a6b1fe904c54dc0da86b4a38b"
  license "GPL-3.0-only"
  head "https://github.com/allyring/pvw.git", branch: "master"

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
              "stty cols 120 rows 40; exec #{bin}/pvw --show-process-name") do |reader, writer, _pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("LISTEN")
        writer.write "q"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    end
    assert_match "4242", output
    assert_match "brewd", output
    assert_match "18080", output
  end
end
