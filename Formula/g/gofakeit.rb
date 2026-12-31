class Gofakeit < Formula
  desc "Random fake data generator written in go"
  homepage "https://github.com/brianvoe/gofakeit"
  url "https://github.com/brianvoe/gofakeit/archive/refs/tags/v7.20.10.tar.gz"
  sha256 "5dda80f21b27d8d69ff3267aee71e1ab5d7209c25f2143276fdf11291f9d07a3"
  license "MIT"
  head "https://github.com/brianvoe/gofakeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cb669b22f826f08140ca1b9d97328ca58fe33a0d18d3a37f4f68989318d0335c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "404642b5540085565f8c93d57b727d62908d8c5b04242f9b2e4b51d11bb181d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "404642b5540085565f8c93d57b727d62908d8c5b04242f9b2e4b51d11bb181d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "90f0337abae0bfffd21ff5669821c9a8a108c4e10ebe3abf643a518c7db9c9bb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "108d4f246a2eed15045829ff09e381ea0ac599cc43653a967120c1a259902398"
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
