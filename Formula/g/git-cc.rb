class GitCc < Formula
  desc "Git extension to help write conventional commits"
  homepage "https://github.com/SKalt/git-cc"
  url "https://github.com/SKalt/git-cc/archive/refs/tags/v0.2.6.tar.gz"
  sha256 "91888a0adb2bc6c4e26b3a95fff239732bec109d8dbe5a04cad81716eb63f15b"
  # Also available under Polyform-Free-Trial-1.0.0, which has no SPDX identifier, or a commercial license
  license "PolyForm-Noncommercial-1.0.0"
  revision 1
  head "https://github.com/SKalt/git-cc.git", branch: "master"

  # Release candidates are not marked as pre-releases
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1fe1f8a602bf01280e86e14208887c2f44a817392378b52c93cfb09572162a26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "31bbace96096e1afb54142d64eb85e85ab26f14be73b725dfddb2fb2881bca33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "31bbace96096e1afb54142d64eb85e85ab26f14be73b725dfddb2fb2881bca33"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6b3eb344361062e022bde4f72d8f352944b577dfb55dc51be8633b59755dd837"
    sha256 cellar: :any,                 x86_64_linux:  "56c1ae7696385dded5ca2aaf1941179cdda3f265ad71f6f660ed18b5623ea0b2"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
    # LICENSE.md links to the full terms by relative path.
    (prefix/"licenses").install "licenses/PolyForm-Noncommercial-1.0.0.md", "licenses/PolyForm-Free-Trial-1.0.0.md"

    generate_completions_from_executable(bin/"git-cc", "--generate-shell-completion",
                                         shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/git-cc --version")

    system "git", "init", "-b", "main"
    system "git", "config", "user.name", "Homebrew"
    system "git", "config", "user.email", "brew@example.com"
    (testpath/"README.md").write "test\n"
    system "git", "add", "README.md"
    system bin/"git-cc", "-m", "docs: add readme"
    assert_equal "docs: add readme", shell_output("git log -1 --format=%s").strip
  end
end
