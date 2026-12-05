class VapiMcpServer < Formula
  desc "MCP server for Vapi AI"
  homepage "https://github.com/vapiai/mcp-server"
  url "https://registry.npmjs.org/@vapi-ai/mcp-server/-/mcp-server-0.4.0.tgz"
  sha256 "b1b4f7300ac5c4a935726e204058a1b3a6f7befc029b2f793cd79afb6b70fe81"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6e2d8fd080bbe5d5b5bb7bb2ddfaa0d762eb0b2ebb71dc271b8f303793cfe7c2"
    sha256 cellar: :any_skip_relocation, all: "6d3fab315db38843571d700960652ce69ce2f5728cc8b58360cd14395832fdff"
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
