class McpUse < Formula
  desc "CLI for mcp-use"
  homepage "https://mcp-use.com/"
  url "https://registry.npmjs.org/@mcp-use/cli/-/cli-5.6.3.tgz"
  sha256 "681b58193e15fb86e863e8c27cf6c444370728fae8dfb55bdceaf35d3c69bca6"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9a32235d9270e0cc323ebc832412a8a4a120b7d457286029cc1d0ec20b9617b3"
    sha256 cellar: :any,                 arm64_tahoe:   "04ac228f4b70d219a7b744380016d9b54e42989905d9e8afc89562b35243d915"
    sha256 cellar: :any,                 arm64_sequoia: "04ac228f4b70d219a7b744380016d9b54e42989905d9e8afc89562b35243d915"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ce3b83eacd957f254f7c5d74ca0cbc9545b7352c8485f02a700ce6e74acb7758"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7e954c992137db9ab11b24519da367453f73cacdbfa7ca2f6cbef9ac7bfa90e6"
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
