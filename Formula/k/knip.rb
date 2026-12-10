class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.54.0.tgz"
  sha256 "f87a085bcd7b8948a963df1e987ca6ab16f178f6cd823e232da4f03cfe7da56c"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dca5ad771adc16c66cbec5ec3e350825113e7f221a7436c4f64aac3d9cfa670e"
    sha256 cellar: :any,                 arm64_tahoe:   "965ee4786ad1ecabe0aa5f9f9aba0c036c8bfcf82c31471f25fdc5aa37138c84"
    sha256 cellar: :any,                 arm64_sequoia: "965ee4786ad1ecabe0aa5f9f9aba0c036c8bfcf82c31471f25fdc5aa37138c84"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9175342c9d85424dcdcff416a646d28663bb9df821647e7b9dd8d6b448fb277f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5117e76d4a5a75785a439a51d86f97614b61f3756d5d1ebc403f092ad3f0ad1b"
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
