class Backport < Formula
  desc "CLI tool that automates the process of backporting commits"
  homepage "https://github.com/sorenlouv/backport"
  url "https://registry.npmjs.org/backport/-/backport-14.0.1.tgz"
  sha256 "e003e1cb72ab15e492fb7b1306fd6c058adb5c48fb3a578351dfcba22c02d99d"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fa02dc69467d8ede0b18b36d5b1daeb0393a0bd3df1d5764f147f76d81da1675"
    sha256 cellar: :any_skip_relocation, all: "ac53a66bb47c09920e5fb902f43e82c5aedacca6f90b5ca4123222e2231eb61b"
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
