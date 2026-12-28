class Dqy < Formula
  desc "DNS query tool"
  homepage "https://github.com/dandyvica/dqy"
  url "https://github.com/dandyvica/dqy/archive/refs/tags/v0.5.2.1.tar.gz"
  sha256 "83374237f15e8418e239684636b45b3d3de0233249166bfa3155c57c23d673d8"
  license "MIT"
  revision 1
  head "https://github.com/dandyvica/dqy.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ec30ee6ac0e1b79cad2612d1c77a3bee62bc578d69cbeb2d20cd25bdb15b3e02"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7caba306fb406d36d7ada0117c9d4cbec818eee2078f82fb4fe91a17f7fe422e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8332215ee46873ec1a9e52da824ff3678a6e6312faf43e1e9d76de83c2bc1119"
    sha256 cellar: :any,                 arm64_linux:   "ffe1fd4db6b9b9d360d3f611b1cfbf3b25df4d2245b4f4b0150f881bcc016774"
    sha256 cellar: :any,                 x86_64_linux:  "ade59c5da6340efbe203c1edf23f1dfae597c82278e62c5c7163256066a3b63f"
  end

  depends_on "rust" => :build

  # The test exercises a DNS query against a loopback UDP fixture.
  allow_network_access! :test

  def fetch
    # Upstream does not include Cargo.lock in release archives.
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--bin", "dqy", *std_cargo_args
  end

  test do
    require "io/wait"
    require "socket"

    assert_match "0.5.2", shell_output("#{bin}/dqy --version")

    server = UDPSocket.new
    server.bind "127.0.0.1", 0
    port = server.addr[1]

    worker = Thread.new do
      raise "Timed out waiting for DNS query" unless server.wait_readable(10)

      query, client = server.recvfrom(2048)
      qname_end = 12
      qname_end += query.getbyte(qname_end) + 1 until query.getbyte(qname_end).zero?
      question = query.byteslice(12, qname_end - 7)

      header = query.byteslice(0, 2) + [0x8180, 1, 1, 0, 0].pack("n5")
      rdata = "\x02ns\x07example\x04test\x00"
      answer = [0xc00c, 2, 1, 60, rdata.bytesize].pack("n3Nn") + rdata
      server.send header + question + answer, 0, client[3], client[1]
    end

    begin
      output = shell_output("#{bin}/dqy NS example.test @127.0.0.1 --port #{port} --no-colors")
      worker.value
    ensure
      worker.kill
      server.close
    end
    assert_match "ns.example.test.", output
  end
end
