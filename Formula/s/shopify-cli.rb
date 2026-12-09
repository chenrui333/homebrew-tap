class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.3.tgz"
  sha256 "baedc4188a6cfbd96cca3e3e192509e4e9dd6cd348af540b85dc2cbe13bff22f"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c1239898a8d808afe712fe26c01c705b6594f024068ee28392e6cfaa0c4d3f83"
    sha256 cellar: :any,                 arm64_tahoe:   "3ba14b0eb76a449fb2aa460f358dd018ed7cf18520f91eb2b8f4e01aee9e9bad"
    sha256 cellar: :any,                 arm64_sequoia: "3ba14b0eb76a449fb2aa460f358dd018ed7cf18520f91eb2b8f4e01aee9e9bad"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d2ef2c5b3d84e5bbe20e598bd0cfdd93d79dd15ea5f2f492125776e8ccccacfa"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7238667d1740bb08ef70f3eba116b3e0530d16830406ba51f111d5ea11a5e255"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    rm_r libexec/"lib/node_modules/@shopify/cli/node_modules/clipboardy/fallbacks/linux/xsel" if OS.linux?
    bin.install_symlink libexec/"bin/shopify"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shopify --version")

    assert_match "app build", shell_output("#{bin}/shopify commands")
  end
end
