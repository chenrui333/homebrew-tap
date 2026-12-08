class Gofakeit < Formula
  desc "Random fake data generator written in go"
  homepage "https://github.com/brianvoe/gofakeit"
  url "https://github.com/brianvoe/gofakeit/archive/refs/tags/v7.18.12.tar.gz"
  sha256 "831cff4a1a92394d5c8906ac75dc17a88b010c487f124ae923bddb88b20d45e9"
  license "MIT"
  head "https://github.com/brianvoe/gofakeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e730a9cecc7d6055b2495422767e5186d7241e166adfd93689fca9b9423fb776"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e32ddfac9582eb04afaa23ce6659272ea49cf10bd54749f53c40d3265c55299c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e32ddfac9582eb04afaa23ce6659272ea49cf10bd54749f53c40d3265c55299c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ea3b73f93e727c863a393aa2a1325f1bec4431cdb9162c7822733be4b4656fb9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "d006fcb38fb38cb88e37dd190cd6debcf60303c1b7ffcf0b5507a32c390744a2"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", *std_go_args, "./cmd/gofakeit"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    assert_equal "7\n7\n7", shell_output("#{bin}/gofakeit number 7 7 -loop=3")
    refute_empty shell_output("#{bin}/gofakeit street")

    output = shell_output("#{bin}/gofakeit brewtest", 1)
    assert_match "could not find function to run", output
  end
end
