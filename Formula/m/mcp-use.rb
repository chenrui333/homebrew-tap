class McpUse < Formula
  desc "CLI for mcp-use"
  homepage "https://mcp-use.com/"
  url "https://registry.npmjs.org/@mcp-use/cli/-/cli-5.7.1.tgz"
  sha256 "596ddde0916fe0f5d2e32e9ca49532798408ea735a0c775a82d3a5e35f4bf632"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cb48b8ce7333eb77c8e6cce8ce04332075bf26f80208c9892c2d8683197bd938"
    sha256 cellar: :any,                 arm64_tahoe:   "170c69056f584121d219a6e1aa220bd499c82dbd95f4d0749e36db5a19bde1b7"
    sha256 cellar: :any,                 arm64_sequoia: "170c69056f584121d219a6e1aa220bd499c82dbd95f4d0749e36db5a19bde1b7"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "7cfe45847d73adc2219a63debea8cfd1fa97250751b87c233e13d01f94a0bc0c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6290c76df3e5df7a39fc3762daa6b044aedd03794ba1f9757a8c218ca562a492"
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
