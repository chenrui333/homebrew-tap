class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.17.0.tgz"
  sha256 "f6ab914d88ed8d413661f938795cc4013b5e639c1519d254340e60fa98ddc61a"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "90a1808c86a0ab2b4582063e1f40d23f897c8fa7a0445d9d182d355f4ea34ca7"
    sha256 cellar: :any, arm64_tahoe:   "548036ab5638d05a4e5e18c36f751223e2aa24272c9c17a8a941ec9555ed9dc9"
    sha256 cellar: :any, arm64_sequoia: "548036ab5638d05a4e5e18c36f751223e2aa24272c9c17a8a941ec9555ed9dc9"
    sha256 cellar: :any, arm64_linux:   "c569f8d616d7ecfed3a074fa5e784d1e1fe8f57a1b4c99fd3a7d5bd3fb33a4d7"
    sha256 cellar: :any, x86_64_linux:  "5b1efcda4c66ee850e63c60ae93f5a7ba4f95cadf555693ad0d820e536dea8ba"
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
