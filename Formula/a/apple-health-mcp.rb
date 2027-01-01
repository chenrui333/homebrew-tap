class AppleHealthMcp < Formula
  desc "MCP server for Apple Health"
  homepage "https://github.com/neiltron/apple-health-mcp"
  url "https://registry.npmjs.org/@neiltron/apple-health-mcp/-/apple-health-mcp-1.4.7.tgz"
  sha256 "7b186b57bcafbb8a87df8c1241c72c578dd74ba030db091cf6b6f3ed3a1904e4"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "37eea1f0ef448cbfe12e5e9c2175d114562a4bd53ef3e4c1db5c59617d528674"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "450234a1c1b43525f6ed8220a71afad59d98a99c0f07b8359ae300d71dc9de8b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a0ede1aad459c7945de93324fea8f21a614adcc6fc3c3ec9d974c53ea9764360"
    sha256 cellar: :any,                 arm64_linux:   "aca9fbc5f01997d51c75dc7251a0c53d287cba93ca87cced9fe2569cd94f18de"
    sha256 cellar: :any,                 x86_64_linux:  "2d5c7205b842bad6aed3b3b53288c7259d753dde0046b3a83ef709af3415a0ce"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")

    system "npm", "install", "--offline", *std_npm_args
    ENV["npm_config_build_from_source"] = "true"
    system "npm", "rebuild", "duckdb", "--prefix", libexec/"lib/node_modules/@neiltron/apple-health-mcp"
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    require "json"
    require "open3"
    require "timeout"

    messages = [
      { jsonrpc: "2.0", id: 1, method: "initialize", params: {
        protocolVersion: "2025-03-26", capabilities: {}, clientInfo: { name: "brew-test", version: "1" }
      } },
      { jsonrpc: "2.0", method: "notifications/initialized" },
      { jsonrpc: "2.0", id: 2, method: "tools/list" },
    ]
    env = { "HEALTH_DATA_DIR" => testpath.to_s, "NODE_NO_WARNINGS" => "1" }
    Open3.popen3(env, bin/"apple-health-mcp") do |stdin, stdout, _stderr, wait_thread|
      begin
        messages.each { |message| stdin.puts(JSON.generate(message)) }
        stdin.close
        responses = Timeout.timeout(30) { Array.new(2) { JSON.parse(stdout.gets) } }
      ensure
        Process.kill("INT", wait_thread.pid) if wait_thread.alive?
      end
      assert_predicate wait_thread.value, :success?
      assert_equal "apple-health-mcp", responses.dig(0, "result", "serverInfo", "name")
      assert_includes responses.dig(1, "result", "tools").map { |tool| tool["name"] }, "health_schema"
    end
  end
end
