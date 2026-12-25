class Ddv < Formula
  desc "Terminal viewer for Amazon DynamoDB"
  homepage "https://github.com/lusingander/ddv"
  url "https://github.com/lusingander/ddv/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "394292f00f1b8c62f545d5590c5cbcfb3fc42b120fed1a7ac3f19bec123d6977"
  license "MIT"
  head "https://github.com/lusingander/ddv.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7f727274816a58f14011da3ea1dfd462256f4eab6d091b76ec1ceeaa67855cb2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b04a631a25b92d7b30a0eb331eb040c2c4e51a877009849699334ac76a328ba2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "982716077f2233d142f513381c981eddb4615a6bee2d03e67e0b5e54c4aac0fd"
    sha256 cellar: :any,                 arm64_linux:   "f172ac9773573c681e06a827a139a02c41f33f44bf2db4b0b9dcc44cc7902f94"
    sha256 cellar: :any,                 x86_64_linux:  "d788ca3a6eefa9243592ee50fd93c25df54fedd0244d75077ae478e6d4e55ce5"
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
