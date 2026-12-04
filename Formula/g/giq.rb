# framework: cobra
class Giq < Formula
  desc "Git CLI with AI-powered commit messages and insights"
  homepage "https://github.com/doganarif/giq"
  url "https://github.com/doganarif/giq/archive/refs/tags/v0.1.4.tar.gz"
  sha256 "d66f7b67138527c087c9a1b421d9717fa9fa91f673e6a12a02aaa571a85bdd9f"
  license "MIT"
  revision 1
  head "https://github.com/doganarif/giq.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9102d1121133baaa1cebb5eeea4f2643c055098a9bee27e19bd1aa2c9626fead"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "65335953de0742665b2360152ef4bc1868a07a9f5f2ff752b54283d2d279095d"
    sha256 cellar: :any_skip_relocation, ventura:       "54807639589164b28a27f1acc2c466b6b3b708ce7f7afd1ba01c5046945f2a41"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "84b4ae33b6ecbf843735047696f41abee9b49bf99bde3c3aec612e6fb67bfc9b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    # `giq --version` is delegated to git and prints the git version instead.
    assert_match "git version", shell_output("#{bin}/giq --version")

    system "git", "init"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "test@brew.sh"
    system "git", "commit", "--allow-empty", "-m", "test"
    (testpath/"untracked.txt").write "brew"

    output = shell_output("#{bin}/giq status")
    assert_match "Git status:", output
    assert_match "?? untracked.txt", output
    assert_match "No staged changes to analyze for AI insights.", output
  end
end
