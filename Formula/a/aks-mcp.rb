class AksMcp < Formula
  desc "MCP server for Azure Kubernetes Service (AKS)"
  homepage "https://github.com/Azure/aks-mcp"
  url "https://github.com/Azure/aks-mcp/archive/refs/tags/v0.0.24.tar.gz"
  sha256 "5eef0c1f7ae63edaa664094144fe68f35eb6b471e17ef07ad4824a637a089469"
  license "MIT"
  head "https://github.com/Azure/aks-mcp.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "541c30dca0aa73cdf54b8d316f4329c6b6f2290f452ccb9d7f54902c412d1a00"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "541c30dca0aa73cdf54b8d316f4329c6b6f2290f452ccb9d7f54902c412d1a00"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b24aafa906a5946060a0cdef10cd3c6f79d2bd414c7f6bb88cf3b2f8f52188b3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5ef0e9deef02294e26176c82e2c7b1b5d035b528ac4b77921a1fc868ea6a29bd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    ldflags = %W[
      -s -w
      -X github.com/Azure/aks-mcp/internal/version.GitVersion=#{version}
      -X github.com/Azure/aks-mcp/internal/version.GitCommit=#{tap.user}
      -X github.com/Azure/aks-mcp/internal/version.GitTreeState=clean
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/aks-mcp"
  end

  test do
    require "open3"

    assert_match version.to_s, shell_output("#{bin}/aks-mcp --version")

    output = shell_output("#{bin}/aks-mcp --enabled-components=nope 2>&1", 1)
    assert_match 'invalid enabled component "nope"; valid values: ', output

    # The server stops as soon as its input closes, so keep it open until the answers are read.
    Open3.popen2(bin/"aks-mcp", "--enabled-components=advisor") do |stdin, stdout, _|
      client = { protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "brew", version: "1.0" } }
      stdin.puts JSON.generate(jsonrpc: "2.0", id: 1, method: "initialize", params: client)
      assert_equal version.to_s, JSON.parse(stdout.gets).dig("result", "serverInfo", "version")

      stdin.puts JSON.generate(jsonrpc: "2.0", method: "notifications/initialized")
      stdin.puts JSON.generate(jsonrpc: "2.0", id: 2, method: "tools/list")
      tools = JSON.parse(stdout.gets).dig("result", "tools").map { |tool| tool["name"] }
      assert_includes tools, "aks_advisor"
    end
  end
end
