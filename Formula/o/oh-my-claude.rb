class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.17.0.tgz"
  sha256 "f6ab914d88ed8d413661f938795cc4013b5e639c1519d254340e60fa98ddc61a"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6a08a4720a21962d077387296a112a6b3a651fa48eee0485fc08e2dc9408ea2f"
    sha256 cellar: :any, arm64_tahoe:   "0bb0f5ef38b71d506e7974bdd2b910b41da124e217c6b030c18670be8857a914"
    sha256 cellar: :any, arm64_sequoia: "0bb0f5ef38b71d506e7974bdd2b910b41da124e217c6b030c18670be8857a914"
    sha256 cellar: :any, arm64_linux:   "0b2c2f507aec8f8ac262c7949380f2e02630c1e0962529a0e02a3ce278662e0a"
    sha256 cellar: :any, x86_64_linux:  "e7a2ade4876cfef5c825e0dc96b6a1a005e21a5818c41adb51be4e2745cb3997"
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
