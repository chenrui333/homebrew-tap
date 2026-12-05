class VapiMcpServer < Formula
  desc "MCP server for Vapi AI"
  homepage "https://github.com/vapiai/mcp-server"
  url "https://registry.npmjs.org/@vapi-ai/mcp-server/-/mcp-server-0.4.0.tgz"
  sha256 "b1b4f7300ac5c4a935726e204058a1b3a6f7befc029b2f793cd79afb6b70fe81"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "939ba63f96e0759b05119a097debca7ee1ae61c523505d1a34e2d407b5d06a48"
    sha256 cellar: :any_skip_relocation, all: "1b0c8fbc138788498f1e692e8d200b29e5020a9a2aff9407850e852bb9ecfca3"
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
