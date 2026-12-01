# framework: urfave/cli
class Pike < Formula
  desc "Tool for determining the permissions or policy required for IAC code"
  homepage "https://github.com/jamesWoolfenden/pike"
  url "https://github.com/JamesWoolfenden/pike/archive/refs/tags/v1.0.17.tar.gz"
  sha256 "6fac6f32bff7c8845fc4fe884d0e418706a04e3be1c1825e7e23263297c07e87"
  license "Apache-2.0"
  head "https://github.com/jamesWoolfenden/pike.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0d503ae95014e80ca98b242c31a3842bb86185dc88790c77a66effabca5bd425"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "182155768cc80af25bcec51ef70a434b8da1a12876679823acde3ae8b7d2f3f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "182155768cc80af25bcec51ef70a434b8da1a12876679823acde3ae8b7d2f3f1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b7523573b0e9843e07a676d33ed925d46ef9256401228e72d8151930d0f187da"
    sha256 cellar: :any,                 x86_64_linux:  "b520956db4b952f5a2d2d11090c4d60babe1d7fa7fcb25660b43361b73f9e46c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/jameswoolfenden/pike/src.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pike --version")

    (testpath/"test.tf").write <<~EOS
      resource "aws_s3_bucket" "example" {
        bucket = "pike-test-bucket-#{Time.now.to_i}"
        acl    = "private"
      }
    EOS

    output = shell_output("#{bin}/pike scan -d .")
    assert_match "s3:CreateBucket", output
  end
end
