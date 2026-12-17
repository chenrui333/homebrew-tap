class Lazyworktree < Formula
  desc "TUI for managing Git worktrees"
  homepage "https://github.com/chmouel/lazyworktree"
  url "https://github.com/chmouel/lazyworktree/archive/refs/tags/v1.54.0.tar.gz"
  sha256 "9022ac1f68ebe67a91eb53c41ff6e72882fe05f42c4d7a5fb8d079135f14f8c8"
  license "Apache-2.0"
  head "https://github.com/chmouel/lazyworktree.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2f1fd23a9e7377d9a2043c9b7df3608109c66ebba8ab1602de29615e48fa2bf8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8833041a285bcf8e20b0f200e8280f030dddcc701feeb04800ab25ec3418f468"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8833041a285bcf8e20b0f200e8280f030dddcc701feeb04800ab25ec3418f468"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "35a5220050793c46a550eb8b3eae8eaf426bad2cb4d4b5581b6023be2e70cca3"
    sha256 cellar: :any,                 x86_64_linux:  "d266ba4d5e4e64f01ed3e8dbf842f5451d451f50d98d505ac73724c9b061668a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=homebrew -X main.builtBy=Homebrew"
    system "go", "build", *std_go_args(ldflags:, output: bin/"lazyworktree"), "./cmd/lazyworktree"

    man1.install "lazyworktree.1"
    generate_completions_from_executable(bin/"lazyworktree", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lazyworktree --version")

    output = shell_output("#{bin}/lazyworktree worktrees get 2>&1", 1)
    assert_match "expected exactly one worktree argument", output
  end
end
