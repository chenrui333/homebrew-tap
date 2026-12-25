class Neoss < Formula
  desc "Interactive terminal viewer for TCP and UDP socket statistics"
  homepage "https://github.com/PabloLec/neoss"
  url "https://registry.npmjs.org/neoss/-/neoss-1.1.11.tgz"
  sha256 "7d6390435eda02ca3157a3ca463e2db0282b774cab211d857bb322f423f2cee4"
  license "BSD-3-Clause"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e25d77e8b5a68f554482b61f46c5dee7cb2206ac9ded68526e1be9cab9aaf12b"
    sha256 cellar: :any_skip_relocation, all: "96bf242abaf3b9b62104d4b9f27283ad6e1b37bbff6944d4ca7abd7256747c09"
  end

  depends_on :linux
  depends_on "node"

  # The test opens a loopback connection for `neoss` to list.
  allow_network_access! :test

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"

    # The user ID is read from a fixed line of `/proc/<pid>/status`, which holds the group ID on current kernels.
    # `neoss` then crashes when no user has that ID, so find the right line and fall back to the number.
    inreplace "build/utils/users.js" do |s|
      s.gsub! "lines[9].trim()", 'lines.find((line) => line.startsWith("Uid:")).trim()'
      s.gsub! '"id -nu " + uid)', '"id -nu " + uid + " 2>/dev/null || echo " + uid)'
    end

    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec/"bin/neoss"
  end

  test do
    require "pty"
    require "socket"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    # Connections with the same address on both ends are hidden, so use two loopback addresses.
    server = TCPServer.new("127.0.0.2", 0)
    client = TCPSocket.new("127.0.0.2", server.addr[1], "127.0.0.1")

    output = +""
    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
                          "stty rows 50 cols 200; exec #{bin}/neoss")
    begin
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("127.0.0.2") && output.include?("ESTAB")
      end
    rescue EOFError, Errno::EIO, Timeout::Error
      nil
    ensure
      Process.kill "KILL", pid
      r.close
      w.close
      Process.wait pid
      client.close
      server.close
    end
    assert_match "Local Address", output
    assert_match "ESTAB", output
    assert_match "127.0.0.2", output
  end
end
