class Pho < Formula
  desc "TUI for GitHub Pull Requests"
  homepage "https://github.com/utkarsh261/pho"
  url "https://github.com/utkarsh261/pho/archive/refs/tags/v1.0.9.tar.gz"
  sha256 "cfdd552f52f910bd5cd3fa19086509cab27fd51ef0d07ebab36a03e8a1d3aff2"
  license "GPL-3.0-only"
  head "https://github.com/utkarsh261/pho.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8f6760104ef23ac77764e6586113dd1477960274342267f69da2c1df2f6cb65f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5e7260f234fb41af0b5d1d38f336877b8ed08d6367f326ac505411a7325c556b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5e7260f234fb41af0b5d1d38f336877b8ed08d6367f326ac505411a7325c556b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "be14dcc12bc783a806758ec9333e722d4f7f58fba77e4d774c880206901de370"
    sha256 cellar: :any,                 x86_64_linux:  "84558d0ec474bfd8351943d32eb42338da70ff4f61e3c75fb6567d20c9731519"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/pho"
  end

  test do
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"pho", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
