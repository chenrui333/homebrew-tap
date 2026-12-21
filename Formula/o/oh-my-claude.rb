class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.25.0.tgz"
  sha256 "a4d5273451b55370c9a3b0b2249eb6160518f981a4fdb5d3194810a798c675f2"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "126daabc62107c3b6f9ab09604f05fcb14ee69c1714018a10074da4c4a553c12"
    sha256 cellar: :any, arm64_tahoe:   "e4955c4f3b9a2ead87a8d4806152a0d70d4843d966b6235502ac28cd46b28152"
    sha256 cellar: :any, arm64_sequoia: "e4955c4f3b9a2ead87a8d4806152a0d70d4843d966b6235502ac28cd46b28152"
    sha256 cellar: :any, arm64_linux:   "5a4979e2d07e3bd566eae3d2d119310ee2626a287a207235f2d57e0e1ae7d255"
    sha256 cellar: :any, x86_64_linux:  "f2a3883b5fb0227dcfdff91c91460f42d2a43ca838e41585dcc8082768909f7c"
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
