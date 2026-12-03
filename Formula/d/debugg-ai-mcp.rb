# spellchecker:off
class DebuggAiMcp < Formula
  desc "MCP Server for Debugg AI"
  homepage "https://debugg.ai/"
  url "https://registry.npmjs.org/@debugg-ai/debugg-ai-mcp/-/debugg-ai-mcp-6.2.18.tgz"
  sha256 "16b6d73f5b543889c17c337814ec917887f7cdfd680fc5d1ddd780c20fec5d2e"
  license "Apache-2.0" # license fix PR, https://github.com/debugg-ai/debugg-ai-mcp/pull/4

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c3691db03fe5a06935098aa5e3c8b9940badbc12b8a5e1e3d3ddb13b7287da80"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "88997eb39b180d60a8ac15ed726ee2ab8613670d885af808affcff742f808fd8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "88997eb39b180d60a8ac15ed726ee2ab8613670d885af808affcff742f808fd8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b2985fccd83a9d29d781f0a459073af8bbaa7d0eb68d113371ce8732a9002e3e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b2985fccd83a9d29d781f0a459073af8bbaa7d0eb68d113371ce8732a9002e3e"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args

    # Remove vendored prebuilt ngrok binary to avoid shipping non-native artifacts.
    ngrok_bin = libexec/"lib/node_modules/@debugg-ai/debugg-ai-mcp/node_modules/ngrok/bin/ngrok"
    rm ngrok_bin if ngrok_bin.exist?

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["DEBUGGAI_API_KEY"] = "test"

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"homebrew","version":"1.0"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized","params":{}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    output = pipe_output("#{bin}/debugg-ai-mcp 2>&1", json, 0)
    assert_match "\"name\":\"check_app_in_browser\"", output
    assert_match "\"title\":\"Run E2E Browser Test\"", output
  end
end
# spellchecker:on
