class McpServerAirbnb < Formula
  desc "Search Airbnb using your AI Agent"
  homepage "https://www.openbnb.org/"
  url "https://registry.npmjs.org/@openbnb/mcp-server-airbnb/-/mcp-server-airbnb-0.5.0.tgz"
  sha256 "6c8ca454c404654ff043a190754f504aed62762c3dc378ca7f46e876af40baf6"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a4dfcddea10384a3ff6a4df014f39e225ea26327c660262d5dbdb04dc704cae3"
    sha256 cellar: :any_skip_relocation, all: "73b224fa3869fa03d4b3975b744e7ad82dca69db13bd933a276952cafb6446e4"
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
