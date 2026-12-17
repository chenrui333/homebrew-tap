class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.157.tar.gz"
  sha256 "4fed76b1fc4d76fade5ca0c7ce3e3718452280eb1eebbb3995837e0044de245c"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "25801adec5c4d9ac9333c3c4da7fd4c43e7f0edd0188622f45c3146889bee0b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7272afb06445026809ab5db0eaece0fa182713bb0066213ef3ae46b4d5db85ab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "91f9445fe49d114b4d1bd9f792b07c3d78e271dc867831b88eec2966114c9b27"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d36d49e9c55ba20060dba1f910340a53a31c3254c7aa29f10d5bf43bdd79ab93"
    sha256 cellar: :any,                 x86_64_linux:  "8a2a528b2ff85d1e96b60cafbcc8dfc3a5423a0e3ded105aa17da9907f067b59"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/RoninForge/budgetclaw/internal/version.version=#{version}
      -X github.com/RoninForge/budgetclaw/internal/version.commit=HEAD
      -X github.com/RoninForge/budgetclaw/internal/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/budgetclaw"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/budgetclaw version")
    assert_match "No activity tracked yet", shell_output("#{bin}/budgetclaw status")
  end
end
