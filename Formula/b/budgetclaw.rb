class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.146.tar.gz"
  sha256 "481e2a4a4b13c441b0c5a1cb9a45f6dafcb751e9b1f6716ef55b6e4841ed759f"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "851b974cdaf014c9d52fe1b0d556d997bf30d487d6de728b4368f891a76f3c43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cb6bebbec82d94f6dd594fc2d799ef9c210ef7c88076379fb4f8b071494656af"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "60c1dea71b509ced16d9d0e6cfcedabb839ea7c31f42a6fff887c32e666ae25b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "53e4524272664702801fe38be72dabad1d209faafd84b49c9d54377f3fefd85b"
    sha256 cellar: :any,                 x86_64_linux:  "b51575ac11f1b30e19e61a02c2673a2b17c3906160decd59ae869fb98b735964"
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
