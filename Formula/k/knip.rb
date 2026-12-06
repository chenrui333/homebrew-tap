class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.52.0.tgz"
  sha256 "b492dacf285d301038327069cee617e0b25822e05528f16a7f8e0b720595f1ef"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2afbde68e97043e638cce3db18336226eb7be803ae23e58bd650c8d3fab5e504"
    sha256 cellar: :any,                 arm64_tahoe:   "7801c00b4e4c88431a46d97a1a0aadf8da066e3f2a31ae6487d02ba365976be9"
    sha256 cellar: :any,                 arm64_sequoia: "7801c00b4e4c88431a46d97a1a0aadf8da066e3f2a31ae6487d02ba365976be9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "bb11c8205ef2a1387e2c95272d4a3b06159499547791155f7a6c37018ee4a5d3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "596ca78c59f92abb26837503eddaa27315acef98ccf83570d5a36dcec97e3221"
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
