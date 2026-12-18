class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.7.tgz"
  sha256 "e42b8527faff5cd981e2edfebc6513fc17fb75564a3e341539e50914570a75db"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c594fe4a64df4d0821f53bd49d1f8a7a3f9c2279c8166c8460e18188409da771"
    sha256 cellar: :any,                 arm64_tahoe:   "59884ea49956923ec25f704554b53310bb0fa3e42c1e42bd95046f969fe8d6ce"
    sha256 cellar: :any,                 arm64_sequoia: "59884ea49956923ec25f704554b53310bb0fa3e42c1e42bd95046f969fe8d6ce"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "41235cb325eb6d1a094b68d5a723d57ef88b60f35f911af1ba2b4ac77cb072a7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "af33214db8e859859c813d5cc6f3e6fbe3ec211e911d03bbff334b78d3dd1bef"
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
