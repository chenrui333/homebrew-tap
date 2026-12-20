class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.21.0.tgz"
  sha256 "f950c6b73056a8f34935a63ba6f972c886131cff92084279249a28f42ef6315e"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d47c52b56c673338c6971be164df2c92376fa0cb4e935013ed56291e9be4d3c2"
    sha256 cellar: :any, arm64_tahoe:   "a1172cbf1bfa7000fa4b09e7868635956db95228b4c77680c97136fe9006d9e2"
    sha256 cellar: :any, arm64_sequoia: "a1172cbf1bfa7000fa4b09e7868635956db95228b4c77680c97136fe9006d9e2"
    sha256 cellar: :any, arm64_linux:   "9c944a5abd39f4d02880d93313615803134cb8ba3763587264f99eda7e336b14"
    sha256 cellar: :any, x86_64_linux:  "13e4d39f58660c08dd7ace25760462a17a77ac2e7da1c82e75a057d43e3860f7"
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
