class Tuistash < Formula
  desc "Terminal user interface for monitoring Logstash"
  homepage "https://github.com/edmocosta/tuistash"
  url "https://github.com/edmocosta/tuistash/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "9c47adb2b730e5ee752d2fe03c33828b6bd16ba1b2679d622065bad674df8256"
  license "Apache-2.0"
  head "https://github.com/edmocosta/tuistash.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "28aebc6f89bfe708bc31668d12577a37661a89c75e51b3b60160c1e3d580510c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "afbdbccff58b6943e37f40ec3f54daa14bd23e719de0d62dd91e00f53a174876"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "dc6ad55cd9146417367576e0c7ad7d9fc12fd0380b9bdd79c1ba244d0057a7b3"
    sha256 cellar: :any,                 arm64_linux:   "2488354e6c2a3999d580cdf0ca0e197250b9190c97f5ce7debe546bff0d57f6d"
    sha256 cellar: :any,                 x86_64_linux:  "86a3d87a1447db086f0b82dcb76415304cbad4e7cc026b3dc3eb7445c684987d"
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

    assert_match version.to_s, shell_output("#{bin}/tuistash --version")

    output = shell_output("#{bin}/tuistash get node bogus", 1)
    assert_match "Invalid info type: bogus!", output

    # Browse a Logstash diagnostic directory instead of a running node.
    (testpath/"diag/logstash_node.json").write '{"host":"brew","version":"9.9.9"}'
    (testpath/"diag/logstash_node_stats.json").write <<~JSON
      {
        "version": "9.9.9",
        "process": { "open_file_descriptors": 1, "max_file_descriptors": 100 },
        "events": { "in": 42, "out": 42 }
      }
    JSON
    (testpath/"diag/logstash_nodes_hot_threads.json").write '{"hot_threads":{"threads":[]}}'
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 160 rows 40; exec #{bin}/tuistash --diagnostic-path diag") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next if output.exclude?("Connected")

          # Open the node tab before leaving.
          w.write "n"
          output << r.readpartial(4096) while output.exclude?("9.9.9")
          w.write "q"
          break
        end
        loop { output << r.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # macOS cannot reap the child while its output is unread.
      r.close
      w.close
      begin
        Process.wait(pid)
      rescue Errno::ECHILD
        nil
      end
    end
    assert_match "9.9.9", output
    refute_match "Panic occurred", output
  end
end
