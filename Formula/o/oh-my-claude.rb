class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.28.0.tgz"
  sha256 "e5b4f1f5680eb8a31e901228998d8d47b90c4402e20514c384e38b239d34bce7"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e601cdb10d3f64115c431284699becd99592f83e5e513a85b0c9698189c00cbe"
    sha256 cellar: :any, arm64_tahoe:   "aeb5651a7ae73846b60937c8f5f4f7add295d73ed99eb68aad4844bc6cbba467"
    sha256 cellar: :any, arm64_sequoia: "aeb5651a7ae73846b60937c8f5f4f7add295d73ed99eb68aad4844bc6cbba467"
    sha256 cellar: :any, arm64_linux:   "d09ed26eb380a21093855eba8ca725236f1e9fb48192900b073e6545ecbe3041"
    sha256 cellar: :any, x86_64_linux:  "c583937e31c0e9620ee111e9a63ccac9b9aaef9993271b7a8078a36fb7b55c72"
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
