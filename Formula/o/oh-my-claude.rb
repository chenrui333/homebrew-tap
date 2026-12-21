class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.24.0.tgz"
  sha256 "c787665ef40dc0c0bd0e20c078912296606d2a7bc1a4252a297e5230e60d668d"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2901baef71685c8249a73144ec1019797f0eb22e85066a4d1c36f3ba4915f5bc"
    sha256 cellar: :any, arm64_tahoe:   "3dfe2f978ddbc3e717898f05071e44c305a8004794771061b1b27f6318f790e3"
    sha256 cellar: :any, arm64_sequoia: "3dfe2f978ddbc3e717898f05071e44c305a8004794771061b1b27f6318f790e3"
    sha256 cellar: :any, arm64_linux:   "7e6969d53d999dbf51a866cd61d2ecc29c0ec9c2d2e4e32c4c735a39efa60ed6"
    sha256 cellar: :any, x86_64_linux:  "03e004dde8f01c7bfecd3c78ffde8532824b2470e3c63c7d05fd09fa646045d8"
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
