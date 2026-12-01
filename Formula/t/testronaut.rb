class Testronaut < Formula
  desc "Autonomous testing with OpenAI functions and browser automation"
  homepage "https://testronaut.app/"
  url "https://registry.npmjs.org/testronaut/-/testronaut-2.2.0.tgz"
  sha256 "8ef3bc6b8c97f9de7392938f15382103f9fd9c3e72a0139822bf00ea1dc2ffc3"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f0dab2af9f5a18e8c9c723352e85a97e2a7f36be01aa675714ee5eecd287e172"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "df994fc68074a256481c420bfdde269e252f43d2c4c527a2f94df1f2c6d5c181"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "df994fc68074a256481c420bfdde269e252f43d2c4c527a2f94df1f2c6d5c181"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e3195bf8ae47a61120990ad6bcddddc5de9b34982ad54546ce633f1dfcf18d19"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "e3195bf8ae47a61120990ad6bcddddc5de9b34982ad54546ce633f1dfcf18d19"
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
