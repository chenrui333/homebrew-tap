class Erldash < Formula
  desc "Terminal-based dashboard for Erlang nodes"
  homepage "https://github.com/sile/erldash"
  url "https://github.com/sile/erldash/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "0c23a3f2fbbafa154eb833cf6a75f9fe9a637f609f691b5e6c530889213d51b7"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/sile/erldash.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fe9d1fd6def2fa349013d25382fb6a5d3f3b40670c54d8e36bf393e163ef8faf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "009085e0cdfcf32567fc1ee276bf927505ade9eba72b88c695bfc8fa98efc6f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c1ca41ef4bd5625fb49b1ecffc94b7d2f013b08bd4b06bf92ae0462cf856d10d"
    sha256 cellar: :any,                 arm64_linux:   "fa282c08298c7b1528cd8b3c82753d89a6b2a003edb75671df34e0c3061b2ff5"
    sha256 cellar: :any,                 x86_64_linux:  "600127fac508b30b0ba93b6d835ac3a93e871e55ebef29e50c7c6a70e1858e9d"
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
