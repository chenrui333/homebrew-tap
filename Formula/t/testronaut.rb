class Testronaut < Formula
  desc "Autonomous testing with OpenAI functions and browser automation"
  homepage "https://testronaut.app/"
  url "https://registry.npmjs.org/testronaut/-/testronaut-2.5.4.tgz"
  sha256 "66a50f51125f81f2995927a7e721e744a95399ea7272cce40e996bcfd83acc75"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1ae218c3ddac911e474421fc669c11ffa4ddcd234f2843fbe1be252117ba350e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "37b208b1e9fd1678eaccd284fb2b83f32555bb874556157c410e8c7972bf6ead"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "37b208b1e9fd1678eaccd284fb2b83f32555bb874556157c410e8c7972bf6ead"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a0ff9696a6f161306753405bd774a01e3b65d84e673f2ba2ab82f6b3074d7a13"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "a0ff9696a6f161306753405bd774a01e3b65d84e673f2ba2ab82f6b3074d7a13"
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
