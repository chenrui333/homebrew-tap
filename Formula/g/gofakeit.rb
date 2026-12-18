class Gofakeit < Formula
  desc "Random fake data generator written in go"
  homepage "https://github.com/brianvoe/gofakeit"
  url "https://github.com/brianvoe/gofakeit/archive/refs/tags/v7.19.1.tar.gz"
  sha256 "e7c35ca027f073da3eb7ba4fc1e234e983e0243cc62f7e8270f36886b94a4052"
  license "MIT"
  head "https://github.com/brianvoe/gofakeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "261dd4f78073dac3c987d3f247cb8a20c3534003d4141b0c723ead5dc9e570fc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "02731b216bf47e13f076ed546a237ee7eba4e70894698e935b81c2d9e278af1b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "02731b216bf47e13f076ed546a237ee7eba4e70894698e935b81c2d9e278af1b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "031fe4abbe684bf82fd6373db0d38dbeecce2f5dd25df22ac2a7d0b1c20ea719"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6b230825225f9ac5d35057e6efbc93b994c5df0683b3c6dba737ad4f522269de"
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
