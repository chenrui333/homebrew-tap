class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.13.0.tgz"
  sha256 "c5b6a32ca741c1d6b857a84739f815afada0f504e3f9bfdf813293eb809c3f01"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d1dd546e7457c511b42d9c903c785d7ef993f565058e3075a1daf80ec6fa5ba9"
    sha256 cellar: :any, arm64_tahoe:   "dd6a94edf1c6069ad97fba1e92548be5a1a3f5ee736b43d9219d214d6ef6e590"
    sha256 cellar: :any, arm64_sequoia: "dd6a94edf1c6069ad97fba1e92548be5a1a3f5ee736b43d9219d214d6ef6e590"
    sha256 cellar: :any, arm64_linux:   "c534bd71f42d9496b06cf2502e0af65950690f1ff35f2984b81f63ec923c8bda"
    sha256 cellar: :any, x86_64_linux:  "06d9c84920490106ad57a66aeecbd9d7ff17ac32c12f9d136bfbbe983aab5a60"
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
