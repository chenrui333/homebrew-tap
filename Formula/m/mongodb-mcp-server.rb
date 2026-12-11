class MongodbMcpServer < Formula
  desc "MCP Server to connect to MongoDB databases and MongoDB Atlas Clusters"
  homepage "https://github.com/mongodb-js/mongodb-mcp-server"
  url "https://registry.npmjs.org/mongodb-mcp-server/-/mongodb-mcp-server-3.5.0.tgz"
  sha256 "9b94d9d6a33d289c1eb1e76c17aa652f8c4add65ea245a53d67d3d17c3604d0c"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6d9955c4299ba176239300a2840035e45f2d9dba3a99e1a26f0522e2705919c7"
    sha256                               arm64_tahoe:   "d94056afa8d9fdce7b43aeddeb354300b441193268a9a9eddcc83ebfa2a6622b"
    sha256                               arm64_sequoia: "d94056afa8d9fdce7b43aeddeb354300b441193268a9a9eddcc83ebfa2a6622b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b346976f2b09b8913ad89897bee70e014c356195999232504661ac9c590ce0fb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "8edfdf8cd830216ea3d75bee6d92e2b50d4ac3efea4d29eb989f40238fa7e233"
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
