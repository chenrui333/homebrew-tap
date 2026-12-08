class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.2.tgz"
  sha256 "1ac3a2fd3ba6c1c1ff24888d6c429e4f899c9ac35a218fc4d7381527a5151d5e"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fce794785251261bc3da1d06512efa36b3828ecb12052139f0f37ffb8d7fea4a"
    sha256 cellar: :any,                 arm64_tahoe:   "5fe8b80f62dc7789d6ca087f0d5de790e8b94cf86e0ebe508610cb323e668ba8"
    sha256 cellar: :any,                 arm64_sequoia: "5fe8b80f62dc7789d6ca087f0d5de790e8b94cf86e0ebe508610cb323e668ba8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "92a56a44dcc0f43c3f05a6cae6fa2c5df5195a6ec8941afcdf3608dedcab1e2b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "cbc6546092664d61d9f82b49cbc32fece1e59992034690540391913562f6f02d"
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
