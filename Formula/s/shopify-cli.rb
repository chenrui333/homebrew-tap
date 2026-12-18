class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.7.tgz"
  sha256 "e42b8527faff5cd981e2edfebc6513fc17fb75564a3e341539e50914570a75db"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "899a2c661209737050af5917acff1c1dc4707c9a5d3e8e5d2aa2586d8dd85a63"
    sha256 cellar: :any,                 arm64_tahoe:   "65462038624f1ba1194bd9be9c618e7ba2ba25cd79ffacc2e370942f37b55f91"
    sha256 cellar: :any,                 arm64_sequoia: "65462038624f1ba1194bd9be9c618e7ba2ba25cd79ffacc2e370942f37b55f91"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a9846725330d1c602561eb647afcdaded8ec4cd4b54929bdef94971a10912946"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "e5e9366fa524eb9c89bc034650931648d310c3b27603a201e441275ffeebeaad"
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
