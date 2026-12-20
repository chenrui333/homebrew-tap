class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.22.0.tgz"
  sha256 "0e1bf0995b13a82eb373268017b3f44597cc9d1193fef68623062c01475fcc31"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5bfb3276927448a1146cc127c67973c5d23a9aa6a7a07d254c31f7a1fab9de3c"
    sha256 cellar: :any, arm64_tahoe:   "dc38b66567eba93e7d5b6c98c376a4fbf4f80c9c133d9e0a91649014a43fb0af"
    sha256 cellar: :any, arm64_sequoia: "dc38b66567eba93e7d5b6c98c376a4fbf4f80c9c133d9e0a91649014a43fb0af"
    sha256 cellar: :any, arm64_linux:   "2e201fba4eb7c7a50a796e7f93b8bc0c900c3a53629553519d0578874d52ad22"
    sha256 cellar: :any, x86_64_linux:  "23b840d3b70f0b4ecae43033e212b131bf10c2a23ab12c287524ee0955b9bb6d"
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
