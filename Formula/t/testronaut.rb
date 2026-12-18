class Testronaut < Formula
  desc "Autonomous testing with OpenAI functions and browser automation"
  homepage "https://testronaut.app/"
  url "https://registry.npmjs.org/testronaut/-/testronaut-2.5.1.tgz"
  sha256 "ee6b787cf0c1a4db674980fdae2e11d13eec5a8477430bd3e275e150b8ab3be8"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e5a027425c3682ed32c9795fcc6f0735f5277b4ebcea5fee14dfc49df395564a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c80f732b591cce58c6f81b17deef0c87ea5d720d06d14ce1c9f0262e108b6148"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c80f732b591cce58c6f81b17deef0c87ea5d720d06d14ce1c9f0262e108b6148"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b4b5c4b1246b38f5434ec21ab1a1230768dbc73b3b6f8877770a9c676395138b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b4b5c4b1246b38f5434ec21ab1a1230768dbc73b3b6f8877770a9c676395138b"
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
