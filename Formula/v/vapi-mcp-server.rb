class VapiMcpServer < Formula
  desc "MCP server for Vapi AI"
  homepage "https://github.com/vapiai/mcp-server"
  url "https://registry.npmjs.org/@vapi-ai/mcp-server/-/mcp-server-0.5.0.tgz"
  sha256 "4f096cce7ad2f79adb7df8e657873c558758a428a1703b09713c3940be6b20f0"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d716952a9cf90b7a4f26750b9852b81eeba667e2477b7240767204c5e8c18827"
    sha256 cellar: :any_skip_relocation, all: "4b5112f4decc676a9d3af14884fc648af31b3b56f85129fc7888667d5dc5ae4c"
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
