class Epiq < Formula
  desc "Distributed terminal-native issue tracker backed by Git"
  homepage "https://github.com/ljtn/epiq"
  url "https://registry.npmjs.org/epiq/-/epiq-1.19.3.tgz"
  sha256 "818c30b665c1164979fa9220c3669c7b050cb8bcbd0cff14f18e15fbd1b811c7"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3d2753337a187deb5bd4e670cc4f6d6f2e348affb253beac66ba06b682587bd5"
    sha256 cellar: :any_skip_relocation, all: "660b8df53bde10a6d33c8eb7fa0f308e3756831cd270c95f8aea5bd26f6bf5ef"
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
    assert_match version.to_s, shell_output("#{bin}/epiq --version")

    assert_match "Unknown command: not-a-real-command", shell_output("#{bin}/epiq not-a-real-command 2>&1", 1)
  end
end
