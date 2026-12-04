class Backport < Formula
  desc "CLI tool that automates the process of backporting commits"
  homepage "https://github.com/sorenlouv/backport"
  url "https://registry.npmjs.org/backport/-/backport-14.0.1.tgz"
  sha256 "e003e1cb72ab15e492fb7b1306fd6c058adb5c48fb3a578351dfcba22c02d99d"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b399645003054121fea05af91c89b8093587c193e32c10f72ff7e2e76c49f59f"
    sha256 cellar: :any_skip_relocation, all: "11182196505a1119e9ffc230e27e3e52a070b5167338c592d9a19c62cb6e6190"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec/"bin/backport"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/backport --version")

    (testpath/".backport/config.json").write <<~JSON
      {
        "upstream": "elastic/kibana",
        "branches": ["7.x", "7.10"]
      }
    JSON

    output = shell_output("#{bin}/backport --dry-run 2>&1", 1)
    assert_match "It must contain a valid \"githubToken\"", output
  end
end
