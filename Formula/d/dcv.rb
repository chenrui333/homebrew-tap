class Dcv < Formula
  desc "TUI viewer for docker-compose"
  homepage "https://github.com/tokuhirom/dcv"
  url "https://github.com/tokuhirom/dcv/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "339d783b115818585b6db348c80e4025816c2c10ff1162dcff16a27feec950c4"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f1cb9dad6d34b153e9044c86836532d19559e4b6e06b9648c739fcf4fa296f37"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8a68b5a6a8097948ecbe16b1fa9b17d2ed9b371d206521102e25b28ad2a0b432"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8a68b5a6a8097948ecbe16b1fa9b17d2ed9b371d206521102e25b28ad2a0b432"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "aee95cb61918d659b639b590c4f8ed8485d035de9d1feb86f89e120879e06b9a"
    sha256 cellar: :any,                 x86_64_linux:  "98cf358c65088b03a24b430939d937871828d4236725b403a7861064a957a24b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build-helpers"

    ldflags = "-s -w"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"dcv", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
