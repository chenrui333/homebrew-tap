class Testronaut < Formula
  desc "Autonomous testing with OpenAI functions and browser automation"
  homepage "https://testronaut.app/"
  url "https://registry.npmjs.org/testronaut/-/testronaut-2.4.5.tgz"
  sha256 "a254573f8f886e4f03cb26b55298cbcbb000141fe5798682e4e96644065bcc3f"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "262740f9dd3f6c78f6f91f6287d1e776efa37d18d1c87c8a729be0ca6703012d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "53b1cfaa62b128307176560777f7197b724d9a31b3c7a3413683ce8b00d2aee6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "53b1cfaa62b128307176560777f7197b724d9a31b3c7a3413683ce8b00d2aee6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8d540d92165ed6cc9c57989400e1c4fa8086c03999cb1aa538323fbaa330c2d0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "8d540d92165ed6cc9c57989400e1c4fa8086c03999cb1aa538323fbaa330c2d0"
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
