class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.30.1.tgz"
  sha256 "eeb5c6a73ee338549bdc7a1548151d4b570b6ce35b2ee715258c6ef6f3dfe70e"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f875fae274ca8532abe431aa9a0aeee87ecd2a07bef14a03f7830050852d16c5"
    sha256 cellar: :any, arm64_tahoe:   "9d25a5c8b7f74f92aede7185bc5516834dd155dec6f77d4700f5a9a52fd307c2"
    sha256 cellar: :any, arm64_sequoia: "9d25a5c8b7f74f92aede7185bc5516834dd155dec6f77d4700f5a9a52fd307c2"
    sha256 cellar: :any, arm64_linux:   "8752cc6d06c2bcf2ba6c53f3c1bff3ddb568748de4abccf362b0efa5569b8202"
    sha256 cellar: :any, x86_64_linux:  "4dc62ce1d6dd03000c60280a359e7e1bd81ba3e300f0b85ac2ea19423732491c"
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
