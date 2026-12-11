class ApifyActorsMcpServer < Formula
  desc "MCP server for Apify"
  homepage "https://docs.apify.com/platform/integrations/mcp"
  url "https://registry.npmjs.org/@apify/actors-mcp-server/-/actors-mcp-server-0.24.0.tgz"
  sha256 "f59d115b89bf24ead1dc181edbb83831598102be523c0eb864fbe2240950cd86"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f8de3f20ac88440f98124a9f2c14c2c93df94ff8e76c797dacf310cd0eaf7394"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "38bc1d4e259ff36aaba054614e0b884557002e4bfa19f03ee5c52dd2855c5f74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "32a0a53af0681647d7a1bd7626d64b046a8a91062b3b6fd5a7cb50f1a582e521"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "32a0a53af0681647d7a1bd7626d64b046a8a91062b3b6fd5a7cb50f1a582e521"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "32a0a53af0681647d7a1bd7626d64b046a8a91062b3b6fd5a7cb50f1a582e521"
  end

  depends_on "node"

  deny_network_access!

  def prepare_package_json
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.delete("devEngines")
    package_json.delete("devDependencies")
    (buildpath/"package.json").atomic_write(JSON.pretty_generate(package_json))
  end

  def fetch
    prepare_package_json
    # Stage through a global prefix: a root-project install aborts on upstream's pinned MCP peer mismatch.
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    prepare_package_json
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["APIFY_TOKEN"] = "test_token"

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"homebrew-test","version":"1.0.0"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
      {"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}
    JSON

    output = pipe_output(bin/"actors-mcp-server", json, 0)
    assert_match "Get detailed information about an Actor by its ID or full name", output
  end
end
