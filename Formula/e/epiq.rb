class Epiq < Formula
  desc "Distributed terminal-native issue tracker backed by Git"
  homepage "https://github.com/ljtn/epiq"
  url "https://registry.npmjs.org/epiq/-/epiq-1.19.4.tgz"
  sha256 "9da45850661b2bd39f88d98d26a1e8928bb0cb99717b5e944f3f25442dcc0fe0"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5caafae9f4cad63bc9205530da748de65436c917bce6c6fe63e971c55df8700d"
    sha256 cellar: :any_skip_relocation, all: "3e8aeefcd05da764bc928e709de8e9843f36685ee1d8f225d06c82475e017647"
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
