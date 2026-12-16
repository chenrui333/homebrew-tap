class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.5.tgz"
  sha256 "9e2e23dddc40c71892638af354c29cc9b4aeb7c5a10a49c074e3931c1e7a1ffc"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d2a922cf859c9dbc3163667ca4a169385521fd9e376b21fd35e8dd5d15039366"
    sha256 cellar: :any,                 arm64_tahoe:   "cd32161fba95f6bd804ec95f677ac534565a36edc303722358fd5dcba1c0c134"
    sha256 cellar: :any,                 arm64_sequoia: "cd32161fba95f6bd804ec95f677ac534565a36edc303722358fd5dcba1c0c134"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1a8e16955c8ab9aa169bce1fda4d8069011597433d8daa4b4bf7afe8b9dad430"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2273812229842a24d65668d57769039954e520a3aeb9ad90477711b6fa15873e"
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
