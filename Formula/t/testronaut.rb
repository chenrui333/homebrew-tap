class Testronaut < Formula
  desc "Autonomous testing with OpenAI functions and browser automation"
  homepage "https://testronaut.app/"
  url "https://registry.npmjs.org/testronaut/-/testronaut-2.4.3.tgz"
  sha256 "a3d48d627333df3b96472bff262039f572ba623be63fd3fadc37c07a2f7c24bf"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "81dee2bdabd463f523dba59a9dd32fe18c9253d1cc43eb72c0672bf39909537c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "80721458fb1e980fcbf6e7d342e771fdcd3f51e98ef97aa40f7c9ffbd4c48276"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "80721458fb1e980fcbf6e7d342e771fdcd3f51e98ef97aa40f7c9ffbd4c48276"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "415fc6d2044c38243983af6be803a6fec7f0e3486cca3974939d8a647c0a9d65"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "415fc6d2044c38243983af6be803a6fec7f0e3486cca3974939d8a647c0a9d65"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output = shell_output("#{bin}/testronaut 2>&1", 1)
    assert_match "Missions directory not found: missions", output

    output = shell_output("#{bin}/testronaut serve 2>&1", 1)
    assert_match "No HTML reports found in missions/mission_reports", output
  end
end
