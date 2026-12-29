class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.59.0.tgz"
  sha256 "3a764e5d5831efa8009f71bd037e75202eb8045e319d406d8e1d3588b135d90f"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f65f31996c490935b406b6b37c4b98d1c3e0d24d27df5fc66f2dd39c37828ec9"
    sha256 cellar: :any,                 arm64_tahoe:   "44a0e62fbb93c7a63fa941eff6299fd4fb7ee1c7aa59072d076e05667775729b"
    sha256 cellar: :any,                 arm64_sequoia: "44a0e62fbb93c7a63fa941eff6299fd4fb7ee1c7aa59072d076e05667775729b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3d88422d090e4eb8740b10369d1141ba74564c2d3dcbc6cc5535b2e33808333c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ca2396351bf462682764a1a8ee857c8d1aedab946070b76acd17c01b9b097f5d"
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
