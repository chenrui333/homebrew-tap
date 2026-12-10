class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.54.0.tgz"
  sha256 "f87a085bcd7b8948a963df1e987ca6ab16f178f6cd823e232da4f03cfe7da56c"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e5a953ad04db00a1e10a8a3ca0f2e16877aac7c3e1f71b9d8bb59744142f2f14"
    sha256 cellar: :any,                 arm64_tahoe:   "2be516f9c635710b155e39169f19b92d4be920f936904c0a3ae50b11d590dd49"
    sha256 cellar: :any,                 arm64_sequoia: "2be516f9c635710b155e39169f19b92d4be920f936904c0a3ae50b11d590dd49"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d7bbf05b5ed7cc8c706e66f61b5a85d43a5b0d8224755564018b31433d93a432"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "952f6726648e25848940c2432f95b8db5ff8724b046aba96175834a2e3c6a578"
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
