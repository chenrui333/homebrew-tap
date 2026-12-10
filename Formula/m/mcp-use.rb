class McpUse < Formula
  desc "CLI for mcp-use"
  homepage "https://mcp-use.com/"
  url "https://registry.npmjs.org/@mcp-use/cli/-/cli-5.6.2.tgz"
  sha256 "c47f4478259d11a5d1aeb848d8407c37171c104d367c9ce11ad0f0a045ad06d2"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "29e0ab66e5574080a4451ac975316702710438e66069bca764dbea33db638454"
    sha256 cellar: :any,                 arm64_tahoe:   "56e0f4d8f2dd7bdd352ca6ccbfe5495bb9bd4ea9d800a81da62fe3175f31497c"
    sha256 cellar: :any,                 arm64_sequoia: "56e0f4d8f2dd7bdd352ca6ccbfe5495bb9bd4ea9d800a81da62fe3175f31497c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b8541a1dd5bde9be9a9dc333080c45962037b280455532c7c08f8360206e0482"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7fefeffb311d31467676f82544f2f3cd1c86cd829c06aa201e4e1c8b7ba7ac53"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args

    if OS.linux?
      # ext-apps vendors Bun platform packages; keep glibc builds but remove
      # musl variants to satisfy linkage checks on Homebrew Linux runners.
      libexec.glob("lib/node_modules/**/@oven/bun-linux-*-musl*").each(&:rmtree)
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcp-use --version")
    assert_match "Not logged in", shell_output("#{bin}/mcp-use whoami 2>&1", 1)
  end
end
