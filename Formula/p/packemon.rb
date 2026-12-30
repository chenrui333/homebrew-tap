class Packemon < Formula
  desc "Terminal tool for generating and monitoring packets"
  homepage "https://github.com/ddddddO/packemon"
  url "https://github.com/ddddddO/packemon/archive/refs/tags/v1.8.35.tar.gz"
  sha256 "262d8350ed313c974f6be8b23cea5796faff8a93f609d1df433cffeb6c7ab137"
  license "BSD-2-Clause"
  head "https://github.com/ddddddO/packemon.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7d4b6caf51e57359e6f8b3e6671bdcf96712ffda274dad9390d7f4b47ebf1e2d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "076bed9f6a2fde0e831e9b615ff4cd038a2a882accccdb4f3b3910130f8ab473"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "daace198b14983ff77e9e8e7a2049afed7ae64641876b579ff9a62ff38e708e2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "aa23066f98b80373633965216abbf9f11838e20f6472396b5252a1d1f97fd12a"
    sha256 cellar: :any,                 x86_64_linux:  "64bd7c8dbe80f12fb97b1803f7f82ce9e220eebff4797199df176ddcd5243c32"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.Revision=brew"
    system "go", "build", *std_go_args(ldflags:), "./cmd/packemon"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/packemon version")

    interfaces = JSON.parse(shell_output("#{bin}/packemon interfaces --json"))
    assert_kind_of Array, interfaces
    refute_empty interfaces
    assert_kind_of Hash, interfaces.first
    assert interfaces.first.key?("InterfaceName")
  end
end
