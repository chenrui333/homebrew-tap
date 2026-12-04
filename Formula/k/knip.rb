class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.51.0.tgz"
  sha256 "d2ee1e19294c40cdf5d5b3c9fad8f31087083122ce2c49b0b25c090c17871d24"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b5ef9e3e31f9cddecbd936aa0c91522e0dcbd0cd99b18ade9737b6faf4e8898d"
    sha256 cellar: :any,                 arm64_tahoe:   "57517a43fb08df4d94fd9cd1ae4505766e267f92e5256f9af7a010c1e4d97372"
    sha256 cellar: :any,                 arm64_sequoia: "57517a43fb08df4d94fd9cd1ae4505766e267f92e5256f9af7a010c1e4d97372"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "81d6a77c4f58ce629fae0636e4caf682781848ed5506526f41d19e6b70cd490c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6ff5f0be06e6a17e828d76f487466a1e970fdb7239afef1d463370ecc5c6ae4b"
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
