class Gofakeit < Formula
  desc "Random fake data generator written in go"
  homepage "https://github.com/brianvoe/gofakeit"
  url "https://github.com/brianvoe/gofakeit/archive/refs/tags/v7.20.10.tar.gz"
  sha256 "5dda80f21b27d8d69ff3267aee71e1ab5d7209c25f2143276fdf11291f9d07a3"
  license "MIT"
  head "https://github.com/brianvoe/gofakeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "92676dc1a9c820f5d597152dd27ec1ace91734ab879b61bb05e4828cd0f7e1cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e099d8b5a10504f7a3d120218312d1143846b542fc1a476fceebcbdf56e5e349"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e099d8b5a10504f7a3d120218312d1143846b542fc1a476fceebcbdf56e5e349"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "92ed685bd536e36d37466db10c65bb2702a2b009cd654c0ee1735765284d1b7e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "d8baf871a08d569b1a12d5ce8640a0530148d216640c5ee09886122848a49801"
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
