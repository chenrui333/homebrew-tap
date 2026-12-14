# framework: urfave/cli
class Pike < Formula
  desc "Tool for determining the permissions or policy required for IAC code"
  homepage "https://github.com/jamesWoolfenden/pike"
  url "https://github.com/JamesWoolfenden/pike/archive/refs/tags/v1.0.18.tar.gz"
  sha256 "7f561c46acb62f6079bb391caa06be2afd23e654bd186023741acf22428713f5"
  license "Apache-2.0"
  head "https://github.com/jamesWoolfenden/pike.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "16781f9576ddcd1489dc8432a2c93fd6aad7e50a47f72b20c670d48e353b49f8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4f4331b53e8ef558fe285d5190f0e31da5c84f34637094beadb03920ce96cff3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4f4331b53e8ef558fe285d5190f0e31da5c84f34637094beadb03920ce96cff3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e36d39010013d895c1f78ef6dd90446dcf3a0531653d73f2e0e22f8d35044902"
    sha256 cellar: :any,                 x86_64_linux:  "c22379e8832da9dda5b8c1b5d05799370c61bb0bcfe4718bd2ed0c718691d799"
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
