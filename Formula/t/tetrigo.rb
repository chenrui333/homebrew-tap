class Tetrigo < Formula
  desc "Play Tetris in your terminal"
  homepage "https://github.com/Broderick-Westrope/tetrigo"
  url "https://github.com/Broderick-Westrope/tetrigo/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "0347e2739e6fd7fc37667eb8873030f700d26e824d124d73ff8eb49c910946a8"
  license "GPL-3.0-or-later"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c6e75eba6ee6552edf87c5676ea39957765e4d82162b8621f4cc627dd6cef85f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4f43c1278c0a6c8f62795e98c87490748003b2cb93cadd6631e5b41b14a1d983"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "de2b0dcfaae17d1bc228c30bce86425b6a0f459bd1d95496b1ad416d91f10c6d"
    sha256 cellar: :any,                 arm64_linux:   "27c55632b3293a3d53dfafb2df2fc69c915683a3f4b2b4df4d0c50e211512d6f"
    sha256 cellar: :any,                 x86_64_linux:  "1403e0efe720ce8c215f838510cb2ba06c1dba38cd59cea0251d111f81d4ec02"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "go", "build", *std_go_args, "./cmd/tetrigo"
  end

  test do
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"tetrigo", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output

    # The game creates its database before it rejects the invalid configuration.
    (testpath/"config.toml").write "invalid"
    output = shell_output("#{bin}/tetrigo menu --db=scores.db --config=config.toml 2>&1", 1)
    assert_match "getting config", output
    assert_match "leaderboard", (testpath/"scores.db").binread
  end
end
