class McpServerAirbnb < Formula
  desc "Search Airbnb using your AI Agent"
  homepage "https://www.openbnb.org/"
  url "https://registry.npmjs.org/@openbnb/mcp-server-airbnb/-/mcp-server-airbnb-0.4.0.tgz"
  sha256 "59e6c83f5b5783257087d50a19616424201e83ff36f99d8b70f563ae91912591"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0735e1bfa461b5e84a84802da6182f9cddf52e2f57cf1e999d749231d6d0dff6"
    sha256 cellar: :any_skip_relocation, all: "6911c5ee7b7a3bfdfcc3b81ba817ca9661242356956038f216a8fb1762261ee7"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    # Skip the startup robots.txt fetch from airbnb.com.
    output = pipe_output("#{bin}/mcp-server-airbnb --ignore-robots-txt 2>&1", json, 0)
    assert_match version.to_s, output
    assert_match "Location to search for (city, state, etc.)", output
  end
end
