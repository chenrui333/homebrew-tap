class McpUse < Formula
  desc "CLI for mcp-use"
  homepage "https://mcp-use.com/"
  url "https://registry.npmjs.org/@mcp-use/cli/-/cli-5.6.4.tgz"
  sha256 "77228478219ffc82ea20133e7085fefa648b6cd1d1cf8b8017bca8da813c83a2"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4fb7b6990c877c78c9e16dcf23d2445ca5bed8e865cc535f823b07da8dabb6dc"
    sha256 cellar: :any,                 arm64_tahoe:   "de53bd02b9c3df1d5f478104a5e2bb7de66bd3228c3c2898a550de37ded2f242"
    sha256 cellar: :any,                 arm64_sequoia: "de53bd02b9c3df1d5f478104a5e2bb7de66bd3228c3c2898a550de37ded2f242"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0f4423b5d60841477d3c0be28510a58582e0be92193b75cac72bb5f40348db3e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1e28565595a67a1c7c7c8863da3af80306dd73c9befaec19198fc62e2ce7890e"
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
