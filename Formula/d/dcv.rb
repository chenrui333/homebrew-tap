class Dcv < Formula
  desc "TUI viewer for docker-compose"
  homepage "https://github.com/tokuhirom/dcv"
  url "https://github.com/tokuhirom/dcv/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "339d783b115818585b6db348c80e4025816c2c10ff1162dcff16a27feec950c4"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9427a871770d50d7f67c23b2b35a8b83c7c48c6fa29b041c3380d4e4c2e1c428"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bb7ecf4cc84b5548edc73875f45ee8fff32999b93c7909126bbe1711a617beec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bb7ecf4cc84b5548edc73875f45ee8fff32999b93c7909126bbe1711a617beec"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e921d8695e593730cecde448eb2569f05bda3d990e6c0dd6edc6d3ea12876971"
    sha256 cellar: :any,                 x86_64_linux:  "d8df631749d27672dedb07643c96b75364c6afe979c555b8e7a7e702a84b2aa7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build-helpers"

    ldflags = "-s -w -X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dcv --version")
  end
end
