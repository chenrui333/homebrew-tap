class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.8.10.tgz"
  sha256 "623ef35815dbbd3d7e7df52ec00d02e684306e1e0aad11d4b992beff398fb304"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7ea97b4c96070620ee33c11c4e86aac213bc775786c8cd001964e40dae621a03"
    sha256 cellar: :any, arm64_tahoe:   "877fbf6d1931c4b018b9581df2465550abd1b5b483ca5a57d57202de4c612a55"
    sha256 cellar: :any, arm64_sequoia: "877fbf6d1931c4b018b9581df2465550abd1b5b483ca5a57d57202de4c612a55"
    sha256 cellar: :any, arm64_linux:   "d4b745bbb8fad71045602a7c5df5ea7674eaefb2181d4e99ec8183a120ebce1a"
    sha256 cellar: :any, x86_64_linux:  "776bcf208ebc0e7f9f7195496da4ad17cca5d779761d8c9fbe2190c2e597f21f"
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
