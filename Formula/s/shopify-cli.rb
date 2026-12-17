class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.6.tgz"
  sha256 "b41ac653531af47014eb6c93e34d98887f18d1b3dfbfb0cd5ab3f4f4aabbfd62"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f6cf230d31fdad68d28883fc08cf812d80cdd123e437b5562185f57f95653146"
    sha256 cellar: :any,                 arm64_tahoe:   "73ff0c98a0767067258eaf3480d8ec07af989494fd0ab605ab9c1d36638bdf52"
    sha256 cellar: :any,                 arm64_sequoia: "73ff0c98a0767067258eaf3480d8ec07af989494fd0ab605ab9c1d36638bdf52"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "7f0383236b1bf6191fe2be751eb070140caaa62abe820e7fd9e8faecd58a4021"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "917735881b3add186244678633a6bb10a22b5b04a62f457fd0b7dfec5e6959ae"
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
