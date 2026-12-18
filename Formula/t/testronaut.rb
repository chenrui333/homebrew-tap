class Testronaut < Formula
  desc "Autonomous testing with OpenAI functions and browser automation"
  homepage "https://testronaut.app/"
  url "https://registry.npmjs.org/testronaut/-/testronaut-2.5.0.tgz"
  sha256 "3db5111f938fea11d00edc871cda0a1a0d50582884c20132d40b6b4a494b5163"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8dce03c65e80723c8f27810f8111c9eca06df1a26bcbe39024ac8b5d52d52903"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5d51ea1a08d4a668fd7dda0b14ea385b3aa658a1fc0606f7273e6af32eee6af8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5d51ea1a08d4a668fd7dda0b14ea385b3aa658a1fc0606f7273e6af32eee6af8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3d3a330b43131713f9b29823e519230676cb6739f83500c056f44717bac4f012"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3d3a330b43131713f9b29823e519230676cb6739f83500c056f44717bac4f012"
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
