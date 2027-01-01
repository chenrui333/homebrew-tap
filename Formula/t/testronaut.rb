class Testronaut < Formula
  desc "Autonomous testing with OpenAI functions and browser automation"
  homepage "https://testronaut.app/"
  url "https://registry.npmjs.org/testronaut/-/testronaut-2.5.4.tgz"
  sha256 "66a50f51125f81f2995927a7e721e744a95399ea7272cce40e996bcfd83acc75"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a9e0383e88a2ceb43c885d198234e145c88df376fac1bc6f019f6d0f425558b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4ef7692fd81784def475a2b6eccdea73be9f212d9439db2e1d60b5f58c6349ab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4ef7692fd81784def475a2b6eccdea73be9f212d9439db2e1d60b5f58c6349ab"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ccfe85abab752d9221182bf68a59f66edb9eb364c63b1fb4175bcffa56fb6af5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ccfe85abab752d9221182bf68a59f66edb9eb364c63b1fb4175bcffa56fb6af5"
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
