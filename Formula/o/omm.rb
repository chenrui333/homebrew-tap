class Omm < Formula
  desc "Keyboard-driven task manager for the terminal"
  homepage "https://github.com/dhth/omm"
  url "https://github.com/dhth/omm/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "92d4d36f13c40fd3b14dc4dde00d0edccdc816706c2238c3429a2a1f2be30842"
  license "MIT"
  head "https://github.com/dhth/omm.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "523c94d828bdf29a8f0554d55a6b04b4f9ad0c111984f58c5b28d8dbe74e834a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c888968b8c37a2e5e9a44c21fd9aaedc1848aea0d74db7bbc711303b9a595253"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c888968b8c37a2e5e9a44c21fd9aaedc1848aea0d74db7bbc711303b9a595253"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a5106aae66f40e2c2553152098e7d61c48370612861a286f3d8f644f6017e21c"
    sha256 cellar: :any,                 x86_64_linux:  "13e3860a35a41466b663adbc9a917611f54e57113e54db37699b73f6817e0c18"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/omm --version")

    system bin/"omm", "--db-path", "tasks.db", "Review the changelog"
    assert_equal "Review the changelog\n", shell_output("#{bin}/omm tasks --db-path tasks.db")
    assert_match "nothing to import", pipe_output("#{bin}/omm import --db-path tasks.db 2>&1", "\n", 1)
  end
end
