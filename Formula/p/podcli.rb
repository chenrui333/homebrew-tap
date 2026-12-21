class Podcli < Formula
  desc "CLI for podinfo"
  homepage "https://github.com/stefanprodan/podinfo"
  url "https://github.com/stefanprodan/podinfo/archive/refs/tags/7.1.0.tar.gz"
  sha256 "d454a9a110f4650cc8f11e739001cafedb5121716a89274a6fd4139c64747711"
  license "Apache-2.0"
  head "https://github.com/stefanprodan/podinfo.git", branch: "dev"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "87d3e39433a40b23e2fc4985bcf9680fbc2923a8f5c1af4511c6ebf0a872e0a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d31491062ae40156facdfb6e84cf2663c05b6531d13e7d36da392c3f78a28e78"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d31491062ae40156facdfb6e84cf2663c05b6531d13e7d36da392c3f78a28e78"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ff7f778e6bee58fb9fc9ed6550b0186e41e778daa5ebccef91b40c5a5f39d368"
    sha256 cellar: :any,                 x86_64_linux:  "675143e62080a9039ead76431170616963dd9f409f9ddf224da16b1aa09be245"
  end

  depends_on "go" => :build

  # The test runs podcli's HTTP health check against a local loopback server.
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/stefanprodan/podinfo/pkg/version.REVISION=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/podcli"

    generate_completions_from_executable(bin/"podcli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/podcli version")

    require "socket"
    server = TCPServer.new("127.0.0.1", 0)
    port = server.addr[1]
    thread = Thread.new do
      loop do
        client = server.accept
        client.readpartial(1024)
        client.write("HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok")
        client.close
      rescue IOError, Errno::ECONNRESET
        break
      end
    end

    begin
      output = shell_output("#{bin}/podcli check http http://127.0.0.1:#{port} 2>&1")
      assert_match "check succeed", output
    ensure
      thread.kill
      server.close
    end
  end
end
