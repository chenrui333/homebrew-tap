class Xerj < Formula
  desc "Local search engine and MCP server for code and documents"
  homepage "https://xerj.org/"
  url "https://github.com/xerj-org/xerj/archive/refs/tags/v1.0.0-rc.106.tar.gz"
  version "1.0.0-rc.106"
  sha256 "550b088b95760b00be94f2621c0c0c12c6984f9054490f2aa327133945511763"
  license "Apache-2.0"
  head "https://github.com/xerj-org/xerj.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-rc\.\d+)?)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3bbb6e7bf552cae4028dae0441530f49f00d21e2f12701bfa820bccc223f9df5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6a10d94f87f3ca6bbbce901268fca8f8acbe52e6a8fc358f5c7154719714d969"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6818252c431bae963cf031a34b0463793374893ed2767ecd4606a57a858abbe6"
    sha256 cellar: :any,                 arm64_linux:   "926d0904fe5688404901d7dc595476600d274a35885a3f892b206f4ea4d46bed"
    sha256 cellar: :any,                 x86_64_linux:  "ff4b1f2facae800ba8dae05b578cd8424a5b991bfacd06d2309e51b5b3a51958"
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
