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
    manifest_sha256 "5a61665664f723f2c1aa77e9c8e75ac35ee7833d4ffbe584f9402c532b3f4c66"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6be4fdcd6a00a257cec353659f7bb2b989cd6548f9d9922c38fc73aeca2de947"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6be4fdcd6a00a257cec353659f7bb2b989cd6548f9d9922c38fc73aeca2de947"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "466a06b0de16b15c0c2b8401c57bcfc8ed054728215f2a067931d9cbcad3c7d5"
    sha256 cellar: :any,                 x86_64_linux:  "451f5dec4582d6d54d7141b6b34608b338aa774f857400ec26d3ac0dcb7915df"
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
