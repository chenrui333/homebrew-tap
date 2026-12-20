class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.19.0.tgz"
  sha256 "c03314a3f11698617e81674b9ce36eb826fcbc9aee59c04a0d934be27989e669"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "babb9844550c3010c1211dd47ca21007147ece35d1975aa7b8f40c3ffd9c81a7"
    sha256 cellar: :any, arm64_tahoe:   "09b43f4be5c9ae336265137aa54aaf6ac4cc093be8d1c8f26ce1636242f34f61"
    sha256 cellar: :any, arm64_sequoia: "09b43f4be5c9ae336265137aa54aaf6ac4cc093be8d1c8f26ce1636242f34f61"
    sha256 cellar: :any, arm64_linux:   "659967706402704795374e9a0a06c2d8ca174be0b4419c57fd00e0763ced2dc4"
    sha256 cellar: :any, x86_64_linux:  "5dec90b1366f92bbed1cbdbaf2e40efccc7308b679695934fc440ec8303ca3e6"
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
