class Podcli < Formula
  desc "CLI for podinfo"
  homepage "https://github.com/stefanprodan/podinfo"
  url "https://github.com/stefanprodan/podinfo/archive/refs/tags/7.0.0.tar.gz"
  sha256 "6c00d0151691a894698d018707ccd7e6324773c394ce052037ea637409efdbea"
  license "Apache-2.0"
  head "https://github.com/stefanprodan/podinfo.git", branch: "dev"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "796b36b2db5a4061bd056a1303fc8b49a2bda66fab0dff59ea7f267c5e3267c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "05b0999445cf406fdcadf914ddc0d2d0c2774d40861c4da734ccb7b949560a20"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "05b0999445cf406fdcadf914ddc0d2d0c2774d40861c4da734ccb7b949560a20"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d5d2a05c77a94a76309bae65bcec311b9fa022b5d9b84a946746bef5f10b48b5"
    sha256 cellar: :any,                 x86_64_linux:  "020631d3b3b6c604fda2835bdfc1d5077dee56eb93fa540b425ff30a171f6b74"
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
