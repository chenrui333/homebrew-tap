class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.56.2.tgz"
  sha256 "6693cbaa4a025dc2e3350868292a8250a23969706b696ba504723a44549d1b5f"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4ec696ec3a59618f0a0841180f8bc0ef5d0539da3383468bc5c12aebde797fd1"
    sha256 cellar: :any,                 arm64_tahoe:   "6c32ccac02dc4b71d5c6b69a39eae97c41dd1c9bce414f01a8a9835bfff422aa"
    sha256 cellar: :any,                 arm64_sequoia: "6c32ccac02dc4b71d5c6b69a39eae97c41dd1c9bce414f01a8a9835bfff422aa"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "16a231197e57c16b5af832959f1d877ccbec583d7430adcad8946c1ab096cf9a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "c4a7ed8da1e1b371633e5e445f8009ba8bbb71fcd9885f4c5b6dce83a1fd1a7b"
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
