class CloudRunMcp < Formula
  desc "MCP server to deploy code to Google Cloud Run"
  homepage "https://github.com/googlecloudplatform/cloud-run-mcp"
  url "https://registry.npmjs.org/@google-cloud/cloud-run-mcp/-/cloud-run-mcp-1.14.0.tgz"
  sha256 "df4d778cbd9698879d487cfbad5fe37a5d60629f94e597f5b98236a6b3e639d4"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dd5cd963134f9e7d9ba89cf6f1dc5b89940c2175eb4a28900f296a4ba78e82f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "91a243af630de108610a6a27a7f594a9dabf9bb96c09d3b90c1d0ae2d3c19e4b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "91a243af630de108610a6a27a7f594a9dabf9bb96c09d3b90c1d0ae2d3c19e4b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "28b22d0ce70d3629cf7d80c225375a8bc35b56edffe5d7af426535b9a64536dd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "28b22d0ce70d3629cf7d80c225375a8bc35b56edffe5d7af426535b9a64536dd"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    system "npm", "install", "--offline", *std_npm_args

    # These optional native prebuilds vary by platform and break `:all` bottles.
    modules = libexec/"lib/node_modules/@google-cloud/cloud-run-mcp/node_modules"
    modules.glob("{bare-buffer,bare-fs,bare-os,bare-path,bare-url}/prebuilds").each(&:rmtree)

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["GOOGLE_APPLICATION_CREDENTIALS"] = testpath/"credentials.json"
    (testpath/"credentials.json").write ""

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    output = pipe_output("#{bin}/cloud-run-mcp 2>&1", json, 0)
    assert_match "Lists all Cloud Run services in a given project.", output
  end
end
