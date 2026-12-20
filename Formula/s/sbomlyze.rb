class Sbomlyze < Formula
  desc "SBOM diff and analysis tool for software supply-chain security"
  homepage "https://rezmoss.github.io/sbomlyze/"
  url "https://github.com/rezmoss/sbomlyze/archive/refs/tags/v0.9.3.tar.gz"
  sha256 "146ad8d564054c2a3f3465fc351b2cd0c3606d2ed0dcb7055221957b56113395"
  license "Apache-2.0"
  head "https://github.com/rezmoss/sbomlyze.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "77e2a0dd1662495d537d2933d8d3d6e4dcad979160c706cb488136dc756ca28d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b8ec22b15f565e9b691166dad8f5f79291fbf906db29534d948f3d1eb7014814"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b8ec22b15f565e9b691166dad8f5f79291fbf906db29534d948f3d1eb7014814"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "150e3d58f190de7db8fb4931e0c589856a43d9deb003c89016b68de723a53b88"
    sha256 cellar: :any,                 x86_64_linux:  "10ffce8086dc8c5176de018789cd6c58581030839bff10827b956ce1d1e9265a"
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
