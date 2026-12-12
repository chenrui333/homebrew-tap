class Lazyworktree < Formula
  desc "TUI for managing Git worktrees"
  homepage "https://github.com/chmouel/lazyworktree"
  url "https://github.com/chmouel/lazyworktree/archive/refs/tags/v1.53.0.tar.gz"
  sha256 "c6c0bb0b0fef627bb93bdd5726a4f835f3f60bf032da693075cc26130b61e34d"
  license "Apache-2.0"
  head "https://github.com/chmouel/lazyworktree.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3b544411f21834e424d2717f190c2f104833ec2cd575931e4a2e8ed558936d30"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d12df98237ba545ab6996af713b1ce3ea92d53d8a4ea6c5d838611f2c8db3cee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d12df98237ba545ab6996af713b1ce3ea92d53d8a4ea6c5d838611f2c8db3cee"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "85f1653bf3cf924c995fffb01f1f975f40900fc04967d6811b197846152d2049"
    sha256 cellar: :any,                 x86_64_linux:  "369d2c133d1f312f78acec4eb3d212266b0d53765253f774f56cb33d4049436f"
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
