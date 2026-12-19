class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.16.0.tgz"
  sha256 "7dbae1481ce44b3f314c9faf760016489ffc4ce02b5585f8dbb65fb4669d6b89"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "049f4e91ea3b4f2b6f849cf81fec3015c563df4ab5a6a30c5aff4317dd459f41"
    sha256 cellar: :any, arm64_tahoe:   "9c2f8e964ae928282db1e9b5c28436584e1941a7f1baf1907c1b8139b5803540"
    sha256 cellar: :any, arm64_sequoia: "9c2f8e964ae928282db1e9b5c28436584e1941a7f1baf1907c1b8139b5803540"
    sha256 cellar: :any, arm64_linux:   "50b286998d6bb75f51ee55de027966e7ebd9f5f6b5981c9270952e7de76877c4"
    sha256 cellar: :any, x86_64_linux:  "a3823519e03a71d0978bdf35523fa01b3e3aa82303f39a0420db00176cdf9441"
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

    # Remove vendored prebuilt ripgrep binaries that cause Mach-O relocation failures
    vendor_dir = libexec/"lib/node_modules/oh-my-claude-sisyphus/node_modules" \
                         "/@anthropic-ai/claude-agent-sdk/vendor"
    rm_r(vendor_dir) if vendor_dir.exist?
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/omc --version")

    output = shell_output("#{bin}/omc test-prompt 'Format a JSON record.'")
    assert_match "Enhanced prompt:\nFormat a JSON record.", output
  end
end
