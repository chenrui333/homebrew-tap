class Csvi < Formula
  desc "Cross-platform terminal CSV editor"
  homepage "https://hymkor.github.io/csvi/"
  url "https://github.com/hymkor/csvi/archive/refs/tags/v1.27.0.tar.gz"
  sha256 "e4ab6f148a92073ca0af1b1a3af64530f3368df791f5e5d0d09cc91102259d41"
  license "MIT"
  head "https://github.com/hymkor/csvi.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f7a2889f7f621abd98b3ce8fc29df303cb0feef29cb107632be5c6644ea2d2ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "358003c06398438b3f7d38fc4d91f9c38d2c9e45139d93f04d711f6d0fe5de32"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "358003c06398438b3f7d38fc4d91f9c38d2c9e45139d93f04d711f6d0fe5de32"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4dbaf041181e8940ac4a06d377e6637cecd789d0e5c652684d1d00bdbb5dc8a1"
    sha256 cellar: :any,                 x86_64_linux:  "a55a7538768f9c7d36df944b3d8596250a58f6622c209cd92889faa66be2b097"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/csvi"
  end

  test do
    input = <<~CSV
      name,score
      ann,1
    CSV

    assert_match version.to_s, shell_output("#{bin}/csvi -version 2>&1")

    output = pipe_output("#{bin}/csvi -auto 'w|-|q|y' 2>/dev/null", input, 0)
    assert_equal input, output.gsub("\r\n", "\n")
  end
end
