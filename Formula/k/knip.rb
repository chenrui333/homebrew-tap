class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.56.2.tgz"
  sha256 "6693cbaa4a025dc2e3350868292a8250a23969706b696ba504723a44549d1b5f"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "564d92cc6ca3da48d12c963b78d00f248df4fec4fa9ee7a2e2e164b4662f8187"
    sha256 cellar: :any,                 arm64_tahoe:   "caa18bcba9def76d4057579e9fa9699943cd2810ec89e31e6d7f0b82ad4339a9"
    sha256 cellar: :any,                 arm64_sequoia: "caa18bcba9def76d4057579e9fa9699943cd2810ec89e31e6d7f0b82ad4339a9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d955ead0bf6fc5422602778b604f6542534aa4a3f14f6af58257a3f5df0a73d2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2999beffe89003ec8d22a2c645b5b522e373a45d7ef7dc18ed1101e21ccae181"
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
