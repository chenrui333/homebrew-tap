class Roumon < Formula
  desc "Goroutine monitor for Go programs using pprof"
  homepage "https://github.com/becheran/roumon"
  url "https://github.com/becheran/roumon/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "e6b63975bd3bc9df06929c07aa894421de849a84f4f6d9df318f37647e90189b"
  license "MIT"
  head "https://github.com/becheran/roumon.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0c62d9ad865d242e176785eea1e97ac937a858ea61888f93398c054c539d1ae6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6e66c79521de3ffb4b45dfce9981660b22c2dbd3e39c3193d670d40b317eb309"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6e66c79521de3ffb4b45dfce9981660b22c2dbd3e39c3193d670d40b317eb309"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "27a9c4db05046554a10c9b0c89602889c424063a029c2a256c039fdecac744d6"
    sha256 cellar: :any,                 x86_64_linux:  "aee6e0e9b842bbbd282f28571476238641bb88c9529385da343f0e24f0fa2751"
  end

  depends_on "go" => :build

  # The test serves a goroutine dump to roumon over a loopback HTTP socket.
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The version comes from Go build info, which is `(devel)` for source archives.
    inreplace "main.go" do |s|
      s.gsub! "info, ok :=", "_, ok :="
      s.gsub! "info.Main.Version", "\"#{version}\""
    end

    system "go", "build", *std_go_args
  end

  test do
    require "pty"
    require "socket"
    require "timeout"

    assert_equal version.to_s, shell_output("#{bin}/roumon -v").strip

    dump = <<~EOS
      goroutine 1 [running]:
      main.brewWorker(0x1)
      \t/src/main.go:12 +0x1d

    EOS
    server = TCPServer.new("127.0.0.1", 0)
    port = server.addr[1]
    server_pid = fork do
      loop do
        client = server.accept
        client.readpartial(4096)
        client.write "HTTP/1.1 200 OK\r\nContent-Length: #{dump.bytesize}\r\nConnection: close\r\n\r\n#{dump}"
        client.close
      end
    end

    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/roumon -host 127.0.0.1 -port #{port}") do |r, w, pid|
      Timeout.timeout(20) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("main.brewWorker")

          w.write "\x03"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
        # macOS cannot reap a child with unread PTY output, so close both ends first.
        r.close
        w.close
        Process.wait(pid)
      end
    end
    assert_match "main.brewWorker", output
  ensure
    if server_pid
      Process.kill("KILL", server_pid)
      Process.wait(server_pid)
    end
  end
end
