class Gofakeit < Formula
  desc "Random fake data generator written in go"
  homepage "https://github.com/brianvoe/gofakeit"
  url "https://github.com/brianvoe/gofakeit/archive/refs/tags/v7.18.12.tar.gz"
  sha256 "831cff4a1a92394d5c8906ac75dc17a88b010c487f124ae923bddb88b20d45e9"
  license "MIT"
  head "https://github.com/brianvoe/gofakeit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a422a0989a08202b2fbe5c6c6e5d0be8396a5b88661eeed9c561d24badc959ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fc23238e6674b62a7096a4bc63f4b8844b932fc225b180717a7718ecf210e218"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fc23238e6674b62a7096a4bc63f4b8844b932fc225b180717a7718ecf210e218"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a3643f552bc921427a633b0abe5a46202bcbd6cd5139a168c53bc608836ecbfd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "4868dd22381f8e9de17b8a8a5c2f7abf1705b5f13d6d43693df635f28e220e27"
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
