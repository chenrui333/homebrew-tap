class Xerj < Formula
  desc "Local search engine and MCP server for code and documents"
  homepage "https://xerj.org/"
  url "https://github.com/xerj-org/xerj/archive/refs/tags/v1.0.0-rc.107.tar.gz"
  version "1.0.0-rc.107"
  sha256 "31ac71f22eee7ec57e855101c90dcca41c39e86b597df2578162cdc47daadbf2"
  license "Apache-2.0"
  head "https://github.com/xerj-org/xerj.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-rc\.\d+)?)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fd622385581509dc114d56cfcd32233b4126f5ff438e4af5003187f87b6cc0b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bbe6411a43be30db1a3f57919bb98294e6b10f4f6fbfd1549ae2f4f4315c436f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1bb24b423c9f7ed7048f1c169e7e780c17bf35a2ba30979eb2dbbaf1c441319e"
    sha256 cellar: :any,                 arm64_linux:   "8c9cab6e7ddeba0043960662a972478b52caf4682e20b6d1f5f078f9189bb5f3"
    sha256 cellar: :any,                 x86_64_linux:  "de8e6a826f0cedfd6f8decca9cf57693465b1c39f72898c9623a3165c0868be0"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  # The test indexes and searches a document over the loopback interface.
  allow_network_access! :test

  def fetch
    cd "engine" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    cd "engine" do
      system "cargo", "install", *std_cargo_args(path: "crates/xerj-server")
    end
  end

  def caveats
    <<~EOS
      This formula builds the public engine. The proprietary Query-1 model
      features shipped only in upstream's release binaries are not included.

      On first use, run `xerj --data-dir #{var}/xerj` in a terminal to get
      the local setup link before starting the background service.

      xerj tells AI agents that they may send a report about their use of xerj
      without asking you if all their tool calls are approved automatically. The
      report becomes a public GitHub pull request or goes to xerj.org. To refuse:
        xerj feedback --consent no
    EOS
  end

  service do
    run [opt_bin/"xerj", "--bind", "127.0.0.1", "--data-dir", var/"xerj"]
    keep_alive true
  end

  test do
    require "socket"

    port, grpc_port = TCPServer.open("127.0.0.1", 0) do |listener|
      [listener.local_address.ip_port, free_port]
    end
    config = testpath/"xerj.toml"
    config.write <<~TOML
      [server]
      es_compat_port = #{port}
      rest_port = 0
      grpc_port = #{grpc_port}
    TOML

    url = "http://127.0.0.1:#{port}"
    with_test_process(bin/"xerj", "--config", config, "--bind", "127.0.0.1", "--insecure",
                      "--data-dir", testpath/"data", "--embed-mode", "lexical") do
      system "curl", "-fsS", "--noproxy", "*", "--retry", "10", "--retry-connrefused", "--retry-delay", "1",
                     "--max-time", "3", "#{url}/_cluster/health"
      system "curl", "-fsS", "--noproxy", "*", "--max-time", "5", "-X", "PUT", "-H", "Content-Type: application/json",
                     "-d", '{"message":"homebrew search fixture"}', "#{url}/brew-test/_doc/1?refresh=true"
      output = shell_output("curl -fsS --noproxy '*' --max-time 5 '#{url}/brew-test/_search?q=message:homebrew'")
      hit = JSON.parse(output).fetch("hits").fetch("hits").first
      assert_equal "homebrew search fixture", hit.fetch("_source").fetch("message")
    end
  end
end
