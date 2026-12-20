class Sbomlyze < Formula
  desc "SBOM diff and analysis tool for software supply-chain security"
  homepage "https://rezmoss.github.io/sbomlyze/"
  url "https://github.com/rezmoss/sbomlyze/archive/refs/tags/v0.9.3.tar.gz"
  sha256 "146ad8d564054c2a3f3465fc351b2cd0c3606d2ed0dcb7055221957b56113395"
  license "Apache-2.0"
  head "https://github.com/rezmoss/sbomlyze.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e42f3fc785dd64d49b3e6108138a5b41169afc6ba16d5caac67ed1e28847fcbc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "580759cfafcf550acdb4d6a0a43330c92c367c00dc0f3ff765ecf936b63050f5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "580759cfafcf550acdb4d6a0a43330c92c367c00dc0f3ff765ecf936b63050f5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4b6ef9f0068117052cb02b725e62035a9eec6136d933987afb1f7723ca2c4f87"
    sha256 cellar: :any,                 x86_64_linux:  "bed83441d5edd1c146004614248f1cdc9da735846ea0a4b9013b6f6db542fcc1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/rezmoss/sbomlyze/internal/version.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/sbomlyze"
  end

  test do
    (testpath/"empty.json").write("{}")

    assert_match version.to_s, shell_output("#{bin}/sbomlyze --version")
    output = shell_output("#{bin}/sbomlyze #{testpath}/empty.json --no-pager")
    assert_match "SBOM Statistics", output
  end
end
