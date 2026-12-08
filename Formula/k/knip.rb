class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.53.0.tgz"
  sha256 "bca2d3ed0ab9b2819b814cd6f91587239b10b9d30cd6ddcb3bb8f0ce5dac5178"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ad45a39a7375d52acd12377698828c8436bda3fe32fde6f0c04d3f138e267c92"
    sha256 cellar: :any,                 arm64_tahoe:   "a79c60efc584867026b9d691a71b6f5ea47c6f1f0895440611bb75078cee41fc"
    sha256 cellar: :any,                 arm64_sequoia: "a79c60efc584867026b9d691a71b6f5ea47c6f1f0895440611bb75078cee41fc"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f80ef2ea513bbdba4b691deed89220707b7506f260b1d94d63d3e41781837282"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "cf4c36fdef38c2dca97fb81eb1f49a43f4b6d25d501b67f285195d8ad84905e6"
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
