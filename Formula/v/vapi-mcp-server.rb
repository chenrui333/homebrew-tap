class VapiMcpServer < Formula
  desc "MCP server for Vapi AI"
  homepage "https://github.com/vapiai/mcp-server"
  url "https://registry.npmjs.org/@vapi-ai/mcp-server/-/mcp-server-0.5.1.tgz"
  sha256 "a7b272c2f1627cb4ed119bbe81641fd47325ef3592d06259b54f0881bb57dc49"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8f44cec56749a74035e21ad4ae18c68b27a6d1c7a644eee8ef58fc7605a03476"
    sha256 cellar: :any_skip_relocation, all: "1b2cbe9634912ff77788bb05369a9226562999d2cbb304097ffd59dddbfc4d1a"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec/"bin/mcp-server" => "vapi-mcp-server"
  end

  test do
    ENV["VAPI_TOKEN"] = "test"

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"homebrew","version":"1.0.0"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
      {"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}
    JSON

    output = pipe_output("#{bin}/vapi-mcp-server 2>&1", json, 0)
    replies = output.lines.map { |line| JSON.parse(line) }
    initialize_reply = replies.find { |reply| reply["id"] == 1 }
    assert_equal version.to_s, initialize_reply.fetch("result").fetch("serverInfo").fetch("version")

    tools_reply = replies.find { |reply| reply["id"] == 2 }
    assistants = tools_reply.fetch("result").fetch("tools").find { |tool| tool["name"] == "list_assistants" }
    assert_equal "Lists up to 10 Vapi assistants", assistants.fetch("description")
  end
end
