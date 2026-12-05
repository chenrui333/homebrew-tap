class Hclq < Formula
  desc "Command-line processor for HashiCorp config files, like sed for HCL"
  homepage "https://github.com/mattolenik/hclq"
  url "https://github.com/mattolenik/hclq/archive/5b31af0dc21001c2ac770c1bea142b0e2ca0ef56.tar.gz"
  version "0.5.3"
  sha256 "d9f1fcf3e282fcceef978754fe16118c31eeb5350294f312b45182cb75967883"
  license "Unlicense"
  revision 1
  head "https://github.com/mattolenik/hclq.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7677e158ad2625492c02f1185c26d1620c198cdf91f2b79d2a00fcfb357cb1d6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "35aa266b1d24e44b1898e2691bdf6c1ffbb3b1e5abc2ab3af50a637b63613013"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "35aa266b1d24e44b1898e2691bdf6c1ffbb3b1e5abc2ab3af50a637b63613013"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e0a2efd5f6e1df1cac93fb741caa6791eca1ee10bf24eec8632685867de8657e"
    sha256 cellar: :any,                 x86_64_linux:  "0e2c6ecff32822ba408859d374b5e4ff4f9217f195b5204244c0b6008eef388c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    (testpath/"test.tf").write <<~HCL
      data "foo" {
        bin = [1, 2, 3]

        bar = "foo string"
      }

      data "baz" {
        bin = [4, 5, 6]

        bar = "baz string"
      }
    HCL

    output = pipe_output("#{bin}/hclq get 'data.foo.bar'", (testpath/"test.tf").read, 0)
    assert_equal "\"foo string\"", output.chomp
  end
end
