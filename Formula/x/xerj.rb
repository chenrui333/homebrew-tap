class Xerj < Formula
  desc "Local search engine and MCP server for code and documents"
  homepage "https://xerj.org/"
  url "https://github.com/xerj-org/xerj/archive/refs/tags/v1.0.0-rc.108.tar.gz"
  version "1.0.0-rc.108"
  sha256 "c06454e074dbeb19312a404f91138bad40a800a6568286d7af70693739bb477a"
  license "Apache-2.0"
  head "https://github.com/xerj-org/xerj.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-rc\.\d+)?)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "96fbc2894e188b90e3f42f921e81d80bc79ed2d817afbd0febec9e7bb5fcedd2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1225196357a1da150a4b84876a446620c3343249ad71e4ac8febdd40e9131358"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9a3bd9287588eddaaf489f6ead4a1772694d948cc321b682231bb8123762edb5"
    sha256 cellar: :any,                 arm64_linux:   "879513be3db0ccee6130c0e31bf5d28e0f7439dfbe4b0741537ce001d441302d"
    sha256 cellar: :any,                 x86_64_linux:  "75434cab92033924d2c13270b7bd7a5649a1ad0f8072b96407ed9671e2a4b033"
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
