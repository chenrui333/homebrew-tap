class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.28.0.tgz"
  sha256 "e5b4f1f5680eb8a31e901228998d8d47b90c4402e20514c384e38b239d34bce7"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4885b7799117249a2bba2e97d21aa8e2704759f5ce94660e5df6fdd3e94dd4f5"
    sha256 cellar: :any, arm64_tahoe:   "63f2b3947182119e43330d491e22e4ddceb823014f9b95fcc0d66227641c173d"
    sha256 cellar: :any, arm64_sequoia: "63f2b3947182119e43330d491e22e4ddceb823014f9b95fcc0d66227641c173d"
    sha256 cellar: :any, arm64_linux:   "34dfcab29da1e909a90bb11a26d7913522bd36329056410ddbce7e4330c61603"
    sha256 cellar: :any, x86_64_linux:  "df1648cf784a7bc62870ca2d480ced259de5a934bef9db220b9cc0959179205a"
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
