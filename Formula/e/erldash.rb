class Erldash < Formula
  desc "Terminal-based dashboard for Erlang nodes"
  homepage "https://github.com/sile/erldash"
  url "https://github.com/sile/erldash/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "0c23a3f2fbbafa154eb833cf6a75f9fe9a637f609f691b5e6c530889213d51b7"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/sile/erldash.git", branch: "main"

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

    assert_match version.to_s, shell_output("#{bin}/erldash --version")

    recording = testpath/"recording.jsonl"
    recording.write <<~JSON
      {"system_version":"Erlang/OTP 28","node_name":"brew@localhost","start_time":"2026-01-01T00:00:00+00:00"}
      {"timestamp":{"secs":0,"nanos":0},"items":{"process_count":{"Gauge":{"value":1234,"parent":null}}}}
      {"timestamp":{"secs":1,"nanos":0},"items":{"process_count":{"Gauge":{"value":1236,"parent":null}}}}
    JSON
    output = +""
    PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 40; exec #{bin}/erldash replay recording.jsonl") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("process_count")

          w.write "q"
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
    assert_match "brew@localhost", output
    assert_match "1,236", output
  end
end
