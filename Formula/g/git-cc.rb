class GitCc < Formula
  desc "Git extension to help write conventional commits"
  homepage "https://github.com/SKalt/git-cc"
  url "https://github.com/SKalt/git-cc/archive/refs/tags/v0.2.6.tar.gz"
  sha256 "91888a0adb2bc6c4e26b3a95fff239732bec109d8dbe5a04cad81716eb63f15b"
  # Also available under Polyform-Free-Trial-1.0.0, which has no SPDX identifier, or a commercial license
  license "PolyForm-Noncommercial-1.0.0"
  head "https://github.com/SKalt/git-cc.git", branch: "master"

  # Release candidates are not marked as pre-releases
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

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
