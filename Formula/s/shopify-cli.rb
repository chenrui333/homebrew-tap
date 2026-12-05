class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.1.tgz"
  sha256 "4a79f816c6cd6236b3e12acd4141ab1aab91c27380cf0a425be874516f4e232d"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d923196cdd39c59f0f723b48464469defb579ef8a06831597dc7d1246087c7db"
    sha256 cellar: :any,                 arm64_tahoe:   "0e86c32523ab176f1a581cf1b7b53eb1e2b9f62b73b69411228b9ff7754125b2"
    sha256 cellar: :any,                 arm64_sequoia: "0e86c32523ab176f1a581cf1b7b53eb1e2b9f62b73b69411228b9ff7754125b2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6dcf841da9d75e1081e1498a1b9a8334cabc98ae3d1d9c4cc1270cd9154fcb8e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "f425af9437efef903463f9ad287c680f656fde627fbbe6559d329c4ab3ef0d1b"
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
