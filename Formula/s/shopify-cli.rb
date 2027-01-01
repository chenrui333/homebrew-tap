class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.10.tgz"
  sha256 "a8f81b286ebde876f284f77f220d66881a723f017eb50a4caaba1796dbd28549"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b8152164dca0ca0b13f0aea84492206ccfede74f36be8214a3a9e5a0ea1551e5"
    sha256 cellar: :any,                 arm64_tahoe:   "7b695a1fdad40edf076e9ae4ec472579546be15cf3a61cac592628d09ad71ad9"
    sha256 cellar: :any,                 arm64_sequoia: "7b695a1fdad40edf076e9ae4ec472579546be15cf3a61cac592628d09ad71ad9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1d29685f793300fc24ea3abfe6f285ef8010a5ec14bb58e33ec382a02b47ca3d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "8bcabf8e68aa14e133da343f0a386c4498151d75e0a635c872ba0e59c85adc5b"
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
