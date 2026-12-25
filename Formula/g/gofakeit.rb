class Gofakeit < Formula
  desc "Random fake data generator written in go"
  homepage "https://github.com/brianvoe/gofakeit"
  url "https://github.com/brianvoe/gofakeit/archive/refs/tags/v7.19.1.tar.gz"
  sha256 "e7c35ca027f073da3eb7ba4fc1e234e983e0243cc62f7e8270f36886b94a4052"
  license "MIT"
  head "https://github.com/brianvoe/gofakeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6a214bf82148c4f0c4b0c607548f23bb3698d421eb0e208b7f2fb699970837a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "49c3b4aa636118a7c172b086c956bc8323ab5e3687d55d06146f98aee130f250"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "49c3b4aa636118a7c172b086c956bc8323ab5e3687d55d06146f98aee130f250"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "caae82a787602253bed5df173dca8036960b57c9c0d82b42b1f825cbce74e004"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3eeb37b6d521e25e466d95db827b153893d655a6e84d50bc3f7007cab3c526f3"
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
