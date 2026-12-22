class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.29.0.tgz"
  sha256 "ee6578717d6a0a013db73bbda6071b5a328c17bdb0d8d21dd48ae6645679bf5b"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8744db78e5f6ee3b85e2308dd60e255a9c53b30b5aeb8a3db9e970c3b9a13cb1"
    sha256 cellar: :any, arm64_tahoe:   "801d3f2bec18831ec60812da364b040d87aac1c09b694e002c0d0636db0ce6ab"
    sha256 cellar: :any, arm64_sequoia: "801d3f2bec18831ec60812da364b040d87aac1c09b694e002c0d0636db0ce6ab"
    sha256 cellar: :any, arm64_linux:   "e5e13d8c4b6d24d798b9dae74a8d3cd6a8397232484c3e8b8deac5013b3b19ba"
    sha256 cellar: :any, x86_64_linux:  "32edde019f12fd4cf3722579eb9efa584a884664a3cf9934b267c42cb724cbd8"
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
