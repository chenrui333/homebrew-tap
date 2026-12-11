class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.149.tar.gz"
  sha256 "d843e4172f104439372c7b2b4d076a3b09bf7d7ad6f9d8d1723b40a4cefffbcf"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "02238785810fb357f4c0193943366827eb7f1215cf64dd109cd6ee44e304bf8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "df3b6aaac509591edacb84b355ad376217d6a44f0e911f899e268ec9636f2520"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "df8ab19f4355ef6ce42b4632e133ce9cbc461524315e5dba62fa5c43863b9bf9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8f57c431eda4c99a04908db6ca6c75a9ae4c36fd56202901fc5ba10c32686a33"
    sha256 cellar: :any,                 x86_64_linux:  "bfb1ef22713f31ca28c6cf247ab4179c5a2e966974fd3a4b4168f20c1c92232c"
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
