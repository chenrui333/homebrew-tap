class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.22.0.tgz"
  sha256 "0e1bf0995b13a82eb373268017b3f44597cc9d1193fef68623062c01475fcc31"
  license "MIT"
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d547322657afbb81e3b98cbd079dad7cd28fa52a763966b24422c1f053f04501"
    sha256 cellar: :any, arm64_tahoe:   "f8a510805989c68625fb387d53edf9840818981d1f72fb371ea3f08361b1ca59"
    sha256 cellar: :any, arm64_sequoia: "f8a510805989c68625fb387d53edf9840818981d1f72fb371ea3f08361b1ca59"
    sha256 cellar: :any, arm64_linux:   "76784ca962eb8e9c8b0a582306114310545b15881c605ef73b412246cb3f389c"
    sha256 cellar: :any, x86_64_linux:  "dfcee9d2a618b8aef16d2ecc66755aca0e1d2db12b6bbb65c43f706cb87da9b2"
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
