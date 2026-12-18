class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.8.tgz"
  sha256 "dcb85229a765fcb6f2898c75dcd0839f50abe682dacc710fe504018cc2bf2b47"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "389b15860ef288880bd94683bea1b26dc561c7a406831e541d8d01cb4dd6a3d1"
    sha256 cellar: :any,                 arm64_tahoe:   "fefabcdfc3c5bc3339d5ac0b13b483da49c1b8eb6d955a277fb195023aa968b6"
    sha256 cellar: :any,                 arm64_sequoia: "fefabcdfc3c5bc3339d5ac0b13b483da49c1b8eb6d955a277fb195023aa968b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f562ddb82259644751c3fb8c39f2a622500531b753a567b0c16c759ff4ff1408"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "158c846576fe58220e9befaf1f42b4936a2302028e26279275b3e4e5603152fd"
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
