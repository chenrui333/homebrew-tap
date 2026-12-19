class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.15.0.tgz"
  sha256 "846b2e326b71923991ccc7b5731a7fd8c6bf525e6b8cf2424823bec9c3c171e7"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a43b535942fe83c211700532098280d640caf5495fe000efa11de12207f3db41"
    sha256 cellar: :any, arm64_tahoe:   "090edc64331d9d0a775258cbb788714b0ab9c1e7ef6c74066c4b6f5b32108fbe"
    sha256 cellar: :any, arm64_sequoia: "090edc64331d9d0a775258cbb788714b0ab9c1e7ef6c74066c4b6f5b32108fbe"
    sha256 cellar: :any, arm64_linux:   "1740f7590acf96c28582b98f0baa73d38fb3789d47c277d86a5e26e6aad3e4a9"
    sha256 cellar: :any, x86_64_linux:  "ed28fe2e7288cc7bb1896e873a03013a92d31e89c27a2b6dd8a91fdfff6c3aea"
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
