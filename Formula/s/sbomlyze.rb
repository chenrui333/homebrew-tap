class Sbomlyze < Formula
  desc "SBOM diff and analysis tool for software supply-chain security"
  homepage "https://rezmoss.github.io/sbomlyze/"
  url "https://github.com/rezmoss/sbomlyze/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "12d905da0f927963e7afe88b96acb9276ded8a052b2c136357ed679a6345686d"
  license "Apache-2.0"
  head "https://github.com/rezmoss/sbomlyze.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4b23e7ba04c6005ad3822b5ecf9f46f52554348891d30a2c3f55d6ee2485d886"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a46b86913d13f8e121bcb0ce1b1b6b6c6c83fba86ca51ae5e1d90ad8bc4cce95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a46b86913d13f8e121bcb0ce1b1b6b6c6c83fba86ca51ae5e1d90ad8bc4cce95"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "621153e66bdf838a0c6b517fe5a80dd885f9b4a37a6e8854fe8376ecef46d71b"
    sha256 cellar: :any,                 x86_64_linux:  "ce58d05d377239b32bd55a762e8362bf36ed64cdec8e7147af3b95681b4864e0"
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
