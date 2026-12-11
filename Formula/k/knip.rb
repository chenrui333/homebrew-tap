class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.55.0.tgz"
  sha256 "11c7deed0e70063386ed14c1a3bd5e29f4101d86290eee25e9d63f0b9adfac57"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c1e92943af0e4c575d2808a557110ac8e78fb1510fbee95275fd0ea5aa08a95e"
    sha256 cellar: :any,                 arm64_tahoe:   "aaba9289642009cab2b27cdfb57e28ee5cc47c1bed278d2ad06e433af54d1c99"
    sha256 cellar: :any,                 arm64_sequoia: "aaba9289642009cab2b27cdfb57e28ee5cc47c1bed278d2ad06e433af54d1c99"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "99d4015806f840b0fe6faab7551ae81261b467fcd5c397d23967691cb684a2c0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "36ea2a887fc48142b299653a205af4cc12f4ff5e4d228855ced060b6dfb83c41"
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
