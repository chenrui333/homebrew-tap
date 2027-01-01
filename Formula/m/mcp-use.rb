class McpUse < Formula
  desc "CLI for mcp-use"
  homepage "https://mcp-use.com/"
  url "https://registry.npmjs.org/@mcp-use/cli/-/cli-5.7.1.tgz"
  sha256 "596ddde0916fe0f5d2e32e9ca49532798408ea735a0c775a82d3a5e35f4bf632"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f921c3e72b27770dfbce55d17bde38820aadb592ea4a871b727cc569aba80198"
    sha256 cellar: :any,                 arm64_tahoe:   "23d7c7630c053690e01807d648f32e81245071d08ef565412ec244c8ddca2ee1"
    sha256 cellar: :any,                 arm64_sequoia: "23d7c7630c053690e01807d648f32e81245071d08ef565412ec244c8ddca2ee1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1d290488f77e5d1ac414f3955a3053f98c9f49641073da2d9825ff1bcca7b892"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "c50b2063ee9131ac86214fd68cb952767051238c5c98cb09cb51bfc09e9209fc"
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
