class Testronaut < Formula
  desc "Autonomous testing with OpenAI functions and browser automation"
  homepage "https://testronaut.app/"
  url "https://registry.npmjs.org/testronaut/-/testronaut-2.2.2.tgz"
  sha256 "3224acbb22acf3d2e1dd3e7c9f3b672427ac8b03d5481f8e18de9a7ea9f66df1"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1a66e5ad8feb1729144caa45e53c3b5e64c4bbbc6df813ab94f57194aed67eb9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "89a1c474879c4cf1f46293c87a385d0d0d840212828bbd8e99c38e645cb96cf9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e8a45842f85831cf87c367179a8e5a909aa427ed0e7024b9a03f679598a2783a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "103319c6ed938ae6b35a01c6f432f0a6bf26b5360bdc01e3184ef591b98d9d35"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "103319c6ed938ae6b35a01c6f432f0a6bf26b5360bdc01e3184ef591b98d9d35"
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
