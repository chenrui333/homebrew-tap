class Gofakeit < Formula
  desc "Random fake data generator written in go"
  homepage "https://github.com/brianvoe/gofakeit"
  url "https://github.com/brianvoe/gofakeit/archive/refs/tags/v7.20.11.tar.gz"
  sha256 "10d9619d3b4e1549e67051e2ebddfcd51e8415c3cbf4e5346e0ac6c571af422e"
  license "MIT"
  head "https://github.com/brianvoe/gofakeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b20a56170474661e772976b859ba2c88ee176b69546b4be4931b00f8946fe456"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cfed6ab3e5eb87dd161cda72f89b8833d0a09ad85da1a92851af30294b1d52bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cfed6ab3e5eb87dd161cda72f89b8833d0a09ad85da1a92851af30294b1d52bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "31f96dc7c036ae97cff8c65a32452c76de403d268128f3a81a3b2de96d83a264"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "dab7172fbe608d848b9d59ab2bfcfcb4f0ce67a0ac098d46d688c008fe57abce"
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
