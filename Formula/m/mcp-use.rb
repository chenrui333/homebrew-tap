class McpUse < Formula
  desc "CLI for mcp-use"
  homepage "https://mcp-use.com/"
  url "https://registry.npmjs.org/@mcp-use/cli/-/cli-5.6.2.tgz"
  sha256 "c47f4478259d11a5d1aeb848d8407c37171c104d367c9ce11ad0f0a045ad06d2"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "78fe513488c391e84d3017e2d3544bcd38bcaaca33e3e305c1c96e722b61610f"
    sha256 cellar: :any,                 arm64_tahoe:   "5ce6a1038e7ded3a22296651b4bb9deadec1ee5bbb946eb677d3426841745bed"
    sha256 cellar: :any,                 arm64_sequoia: "5ce6a1038e7ded3a22296651b4bb9deadec1ee5bbb946eb677d3426841745bed"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c6ed146b6dd87328e316dfe3100dccdefa71efe799d3839165ee9a99b12343f1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "d4d0553b539a3ad7badcd3012cb0d5d0dc709facc166ee72fe657e49c0dc51e2"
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
