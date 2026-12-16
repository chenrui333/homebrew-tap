class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.154.tar.gz"
  sha256 "3b07e057017f0c7af97fe2f65b14f74e9a4fca0e6a8ab625326c520d21dfa7ad"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0b9f8085fb49cc53fcb250b280f4ce4e68c09dec432d89249ce059264eca76e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "111711c5a2f9de63448abd9f4f237d54fcab3075c1592b884a1fb795ae86c7ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "067c3d29d3c47d53685c1b27bfda6bd38727681bd174883140b33de4d8e89c51"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d59b42e9ef420fd0bf6aed51657a9e2b41ef0334673085bc44f65921c0323140"
    sha256 cellar: :any,                 x86_64_linux:  "e0966b8ab3893c8cc011848b14b746d5ec0c9843efac1aef79f7bebdb6d3fe9d"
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
