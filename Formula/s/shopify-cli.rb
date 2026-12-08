class ShopifyCli < Formula
  desc "CLI which helps you build against the Shopify platform faster"
  homepage "https://shopify.dev/"
  url "https://registry.npmjs.org/@shopify/cli/-/cli-5.2.2.tgz"
  sha256 "1ac3a2fd3ba6c1c1ff24888d6c429e4f899c9ac35a218fc4d7381527a5151d5e"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2f4ccf4d08b3c73938dca1708b3a456a11ce063d5bf1b143cc3a09802b62c67d"
    sha256 cellar: :any,                 arm64_tahoe:   "0acfe69b9d7793b4663cbd35bb0735a9b90b0632d0fc1f793dec336d2b29814a"
    sha256 cellar: :any,                 arm64_sequoia: "0acfe69b9d7793b4663cbd35bb0735a9b90b0632d0fc1f793dec336d2b29814a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "259b4501abec673ebec0b717f0c9ae90d8386ede7b7815e91a77adcec3df44ca"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6f795302664d56b42d010113c1ccba6bde63e125283a7ad4eea0c047c6426e97"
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
