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
    manifest_sha256 "ed74bb37ff1191083a0c2c84d2e35dcfd67f1a08e333bdab5650c68f36b0c022"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "29f9966199fc86e5b9f1220f41c1e3c140d2c561e63f247552df7627f18e609b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "29f9966199fc86e5b9f1220f41c1e3c140d2c561e63f247552df7627f18e609b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1f97014eae3abe1ae9b2c7ab6964a11b4bf43e4154b476f768f9b61262cd521e"
    sha256 cellar: :any,                 x86_64_linux:  "2e5185335f0a1b7ddf69c9fe990bf86f0cec11d26a1cfd98339bd352195d55eb"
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
