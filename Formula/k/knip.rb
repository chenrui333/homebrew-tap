class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.51.1.tgz"
  sha256 "c6994e57b2e16d48747b88982c3c3a25c8079e634845c00e4cf38715ed590dbf"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "467fdd7df52dd25202a5824f7371e4f1ba8839876dba6ff32e8ba821bce4ef93"
    sha256 cellar: :any,                 arm64_tahoe:   "a618c13283d9d3c1cf363fb7e2490ebc8e27c77f3a0605df3176c8dfb59857cf"
    sha256 cellar: :any,                 arm64_sequoia: "a618c13283d9d3c1cf363fb7e2490ebc8e27c77f3a0605df3176c8dfb59857cf"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "150dc1e785b17c9ca7769e15d99c31a8db04bf28bd9d538bab4ccbdef6bb11d3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3a3144ee578e83c77efdfa88eba14d9eea3f37dae4ed07bdd1a495c40c74b7f6"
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
