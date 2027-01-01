class Lazyworktree < Formula
  desc "TUI for managing Git worktrees"
  homepage "https://github.com/chmouel/lazyworktree"
  url "https://github.com/chmouel/lazyworktree/archive/refs/tags/v1.55.0.tar.gz"
  sha256 "2d39dbb6f0ac376e0f1d0fd82b744f66439f6f0b2542f07d34af24a101c7c502"
  license "Apache-2.0"
  head "https://github.com/chmouel/lazyworktree.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "99dc43c9c9362cd0e8dccb45e77910d9f7fa1aa5372b2b1d8c5f5b8dabe73b81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4b22dd24e1ba2387c2e09579b274f87cd82a31fd716edbf4031f350fbe971ed6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4b22dd24e1ba2387c2e09579b274f87cd82a31fd716edbf4031f350fbe971ed6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b37a1b594510c9b7af945b61a2cf38afa72f9512db3162382e5b759be503a6a0"
    sha256 cellar: :any,                 x86_64_linux:  "47b07bc1aee813d8f0c845bbb7c4ea432943b01d319520d37bf4db6b3e2d3c08"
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
