class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.163.tar.gz"
  sha256 "2a73670ca4980f335dca84169d0f27b0234a4650e69c47ee6970a418d21ab4d0"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f4889b7c75b7b8979de34091b6d59283b2a89ea937aa753527f2089e25e4ed01"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8975c5a2f523792cc4d001ee790d8de2cae9ef78d37b50eb71db389c676ae8a5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "53747298291b980f692f920124b032ec09251bf845cfeed51c32b118c71370bf"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "cf55897f373fe97b670e3ebc5776caf4df5b58098e3b87605e7f880e6aa4ba2d"
    sha256 cellar: :any,                 x86_64_linux:  "f6e3c6157f452ce80881c7e7f106e08d9a41c83f53c8eb62271d553180f173d6"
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
