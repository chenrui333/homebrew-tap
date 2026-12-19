class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.159.tar.gz"
  sha256 "338998da4593d4c8210dfe8be59ae717f2e4839b062c2f87b09677a4666d7679"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f50702a3956aa45680f306a07fcef17b01cd53299d64acd183c4f9a60f1f22c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5b778ad7dea6de5d8af317206a0ffc5ea25b59c5a95aa366801fc6b1c36b6ace"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "07435ea19bc04ba0edee8a8226f871b7cfb773a0673e0d6e163e0bf9846916be"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d803d9ee1ffe4c08897dbd34150b731aeb48202384f6bcbe3ed81057208eeb7e"
    sha256 cellar: :any,                 x86_64_linux:  "af5969e8e5c4564e30115d89de6b3ef72cd36bffa7f40888001af22b9fa25e8c"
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
