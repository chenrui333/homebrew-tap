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
    manifest_sha256 "a07da466c9012987c6d564161cd3ad4f2e8ca79f654fc3b54e3ed58ba102903c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bcbde09f51e294e19d840a104b6723574b3256e588d02a6b4f33c3e5ccbf4f03"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bcbde09f51e294e19d840a104b6723574b3256e588d02a6b4f33c3e5ccbf4f03"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e935a5b36444062ed59efd67b1b8e13ac294caffcfc19785556cda6257dd51e8"
    sha256 cellar: :any,                 x86_64_linux:  "5d5a291c65c5276d9932f9d49287245786abb9bcc785534a2e352a7014adbb97"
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
