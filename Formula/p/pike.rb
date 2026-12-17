# framework: urfave/cli
class Pike < Formula
  desc "Tool for determining the permissions or policy required for IAC code"
  homepage "https://github.com/jamesWoolfenden/pike"
  url "https://github.com/JamesWoolfenden/pike/archive/refs/tags/v1.0.19.tar.gz"
  sha256 "bd326003e949ab854f37c38a509bc98a8f5aca8750e2d7118dd1e866f5cabbb3"
  license "Apache-2.0"
  head "https://github.com/jamesWoolfenden/pike.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cd9bff68a998be7020f81672a61b1735f1f0aab0f64b700cd2105b38d783efd0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bab37651037b90a3deb746e2d1b3f189b2617e7a6bb195023c6ed699129b9671"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bab37651037b90a3deb746e2d1b3f189b2617e7a6bb195023c6ed699129b9671"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1d547918c1ef19975f21f8f70d03b13f9754ae042e4644c34339a939e0606f3c"
    sha256 cellar: :any,                 x86_64_linux:  "8a5a8e812e83e4e99e869f3195817dff293891f2cb8aba3ac9c868fd0f1e3bdb"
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
