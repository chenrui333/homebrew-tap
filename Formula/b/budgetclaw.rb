class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.142.tar.gz"
  sha256 "d22f22f3dc828580e3020715bbe52be256fa6da68d3e7e04b522471470da329c"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6a343ef20d8d80195271e1a34d4fc9b89fac3233658808d80ffc8f64570dd526"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cefb8125b4c6f66e8cd9660ea907eec4c13f8eb673b080782f759f5e5ce78550"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f46b3f3742bfc084c55f8aa39c1d624b8a5a1321d12c2634d46694aa7fd0856d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "31474aed09676ce3d35e0249210de2155cde164af994a24887b28236481d4847"
    sha256 cellar: :any,                 x86_64_linux:  "72f396371f0fb6af844e307c9bde749c5390d622303e5bf1f2514dc207a180e5"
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
