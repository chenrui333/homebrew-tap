class Froggit < Formula
  desc "Modern, minimalist Git TUI"
  homepage "https://froggit-docs.vercel.app/"
  url "https://github.com/thewizardshell/froggit/archive/refs/tags/v1.4.0-beta.tar.gz"
  sha256 "5e767ed029bae03e3fa7ad0b4dfefb10e1d378eede0dffe4a98d6358ab39338f"
  license "MIT"
  head "https://github.com/thewizardshell/froggit.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-beta)?)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2f8ac9946d5285e0d34d380ca2598e1f760bbd314730aad1c4bc99fef831a3bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2f8ac9946d5285e0d34d380ca2598e1f760bbd314730aad1c4bc99fef831a3bd"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "2f8ac9946d5285e0d34d380ca2598e1f760bbd314730aad1c4bc99fef831a3bd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5f66ced7923d6085a46579e4f5a19a6e9bdd3e600239261bd2bb0b3282dfa6a6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3f504b9d10b4276a83a81b75bfd753af627613e2b58deda5347f24fa19827635"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # `version` already carries the prerelease suffix.
    system "go", "build", *std_go_args(ldflags: "-X main.VERSION=#{version} -X main.PRERELEASE=")
  end

  test do
    assert_match "Version: #{version}\n", shell_output("#{bin}/froggit -version")
    assert_match "Keyboard Shortcuts", shell_output("#{bin}/froggit -keys")
  end
end
