class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.50.0.tgz"
  sha256 "fe2084ea43374b130305f58aa2faf93336ddc092dfa843226ab8adeb7b0f24e8"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a1b68ebe21881948e90bb61de3fd3022555e42d63942853e21eda9a5eb07ed75"
    sha256 cellar: :any,                 arm64_tahoe:   "3ee5a9ec5cf126b9f7b9c24a9d88b8c50d48cac4535e7e473e7335c1e10511c5"
    sha256 cellar: :any,                 arm64_sequoia: "3ee5a9ec5cf126b9f7b9c24a9d88b8c50d48cac4535e7e473e7335c1e10511c5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "608b1635e58d68ead8faf3d983a92125721a35360618c115606277dfaccf31b2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "db30963431cd20438f1af6bdce2960fca73fa700edafa541b0ed3ee5b77cb235"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"package.json").write <<~JSON
      {
        "name": "my-project",
        "scripts": {
          "knip": "knip"
        }
      }
    JSON

    assert_match version.to_s, shell_output("#{bin}/knip --version")

    system bin/"knip", "--production"
  end
end
