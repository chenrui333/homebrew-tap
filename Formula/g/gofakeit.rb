class Gofakeit < Formula
  desc "Random fake data generator written in go"
  homepage "https://github.com/brianvoe/gofakeit"
  url "https://github.com/brianvoe/gofakeit/archive/refs/tags/v7.20.3.tar.gz"
  sha256 "3db054422092c5eaa5238c1eb9d0ae72bf73de3ee6806e6ac661184f4000a99d"
  license "MIT"
  head "https://github.com/brianvoe/gofakeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "47176a8ff2fcee9a999438213be83f0a7b143a1ffb41f4c2dfa483ccf2dc09b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c6307508d190a5e805313ce6b0d636c081c8f015607ed9116ab7d207d456addd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c6307508d190a5e805313ce6b0d636c081c8f015607ed9116ab7d207d456addd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4090c663d56c41a15b56c479d706e2732d8445459401a527fec056f807c42fac"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "dc9aa6a23887c0d13aae8a8e4973eb93483a133909860a4dd026c9de059fbd8c"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", *std_go_args, "./cmd/gofakeit"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    assert_equal "7\n7\n7\n", shell_output("#{bin}/gofakeit number 7 7 -loop=3")
    refute_empty shell_output("#{bin}/gofakeit street")

    output = shell_output("#{bin}/gofakeit brewtest", 1)
    assert_match "could not find function to run", output
  end
end
