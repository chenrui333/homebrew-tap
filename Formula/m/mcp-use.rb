class McpUse < Formula
  desc "CLI for mcp-use"
  homepage "https://mcp-use.com/"
  url "https://registry.npmjs.org/@mcp-use/cli/-/cli-5.5.0.tgz"
  sha256 "a9512ec37e8707ae7de27b36767952eeabbfea3069a9a6af320fa7aac53b25ba"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "46a322ab4fa8e3f2df6d26b47ad01553e4722f2156d4815774771c4c3929bd23"
    sha256 cellar: :any,                 arm64_tahoe:   "49544f804c684ad2be0736ab881c7ee3c4b461ae94fe853733a318be42b6bff8"
    sha256 cellar: :any,                 arm64_sequoia: "49544f804c684ad2be0736ab881c7ee3c4b461ae94fe853733a318be42b6bff8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2e11f099fd369da85660a3d7cc620d0213e1db985b5e7d795b80f4037c44e8c4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "403e2d9d8473e49d2301a12830c2885b8c5851c450aa3d78b11633dd8dab2d7a"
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
