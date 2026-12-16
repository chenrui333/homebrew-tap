class MongodbMcpServer < Formula
  desc "MCP Server to connect to MongoDB databases and MongoDB Atlas Clusters"
  homepage "https://github.com/mongodb-js/mongodb-mcp-server"
  url "https://registry.npmjs.org/mongodb-mcp-server/-/mongodb-mcp-server-3.6.0.tgz"
  sha256 "5e5e13bf98b3bb8781a3e06a271f24cd2393d8500c9bcc64afb803f889dcbe16"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cca3f1cd1e18f592f5458fdd0539a768d57d02d7dfb2e785cfa87262c6e3d5a7"
    sha256                               arm64_tahoe:   "3dfaa375789e25a2f416c1559891fbaf564b7511dc6a85e56f81aa66f7c0b337"
    sha256                               arm64_sequoia: "3dfaa375789e25a2f416c1559891fbaf564b7511dc6a85e56f81aa66f7c0b337"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "87e28adcb3148833e46613d8864c3ad8d570eda2294a9b384184c18d4ed9b6ed"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5afb76d84b05ae0b2942d32cf1cdf41544eff8fac746d31dc1647cb1aaeef3d8"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    if OS.linux?
      # ext-apps vendors Bun platform packages; keep glibc builds but remove
      # musl variants to satisfy linkage checks on Homebrew Linux runners.
      libexec.glob("lib/node_modules/**/@oven/bun-linux-*-musl*").each(&:rmtree)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mongodb-mcp-server --version")

    output = shell_output("#{bin}/mongodb-mcp-server --httpPort 65536 2>&1", 1)
    assert_match "Invalid httpPort: must be at most 65535", output
  end
end
