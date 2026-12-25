class Ddv < Formula
  desc "Terminal viewer for Amazon DynamoDB"
  homepage "https://github.com/lusingander/ddv"
  url "https://github.com/lusingander/ddv/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "394292f00f1b8c62f545d5590c5cbcfb3fc42b120fed1a7ac3f19bec123d6977"
  license "MIT"
  head "https://github.com/lusingander/ddv.git", branch: "master"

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

    assert_match version.to_s, shell_output("#{bin}/ddv --version")

    env = {
      "AWS_ACCESS_KEY_ID"     => "brew",
      "AWS_SECRET_ACCESS_KEY" => "brew",
      "AWS_MAX_ATTEMPTS"      => "1",
    }
    command = "#{bin}/ddv --region us-east-1 --endpoint-url http://127.0.0.1:1"
    output = +""
    PTY.spawn(env, "/bin/sh", "-c", "stty cols 120 rows 40; exec #{command}") do |r, w, pid|
      Timeout.timeout(60) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("failed to list tables")

          w.write "\x03"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("TERM", pid)
        rescue Errno::ESRCH
          nil
        end
      end
    end
    assert_match "ERROR: failed to list tables", output
  end
end
