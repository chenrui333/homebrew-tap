class Brows < Formula
  desc "GitHub release browser for the terminal"
  homepage "https://github.com/rubysolo/brows"
  url "https://github.com/rubysolo/brows/archive/refs/tags/v0.1.3.tar.gz"
  sha256 "d10d13f2fcaa4208f50b872971ea198fcdbebaedb710dbbe1cd70d3210cc9562"
  license "MIT"
  head "https://github.com/rubysolo/brows.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2aea04b57104e653d131e6044c8d4b55be3817ed24c84ad83beaa87893db7c96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f7bf317bbfabfe4882dc156299b48b31df0cd432eaac61c5ee3e1cf2b2ac706e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f7bf317bbfabfe4882dc156299b48b31df0cd432eaac61c5ee3e1cf2b2ac706e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "45b1d7eee798bb16fa68dde610545995e190dd7da59cae2f657418ba534c8d1c"
    sha256 cellar: :any,                 x86_64_linux:  "6f44bbac7e4f21ba60689d1499e8c73c9ac429286f5f9618aec5c8cad7e12111"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/brows version", 1)

    assert_match "no default organization configured", shell_output("#{bin}/brows brew", 1)

    (testpath/".config/brows.yml").write "default_org: homebrew\n"
    output = shell_output("GITHUB_OAUTH_TOKEN=test #{bin}/brows brew not-a-version 2>&1", 1)
    assert_match "Error parsing current version", output
    refute_match "panic:", output
  end
end
