class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.10.tgz"
  sha256 "a8f81b286ebde876f284f77f220d66881a723f017eb50a4caaba1796dbd28549"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3ca8635ace85355095a8fe1c6b67f76913ef2d1cc63084f075a68e372d226b34"
    sha256 cellar: :any,                 arm64_tahoe:   "3b377a7f433fd99fbb333d9e9bf20149013e964a777eac0e16eee92a35f8934c"
    sha256 cellar: :any,                 arm64_sequoia: "3b377a7f433fd99fbb333d9e9bf20149013e964a777eac0e16eee92a35f8934c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "06c0a4f55951c4e4c0df58fa15b12c197449f91fa2b45319100a4449ba5c3dbd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "da012f564bb29b35a017567656e282e1a5ace4d6922765d9aa03e2df2cebce5f"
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
