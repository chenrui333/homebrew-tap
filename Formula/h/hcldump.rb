class Hcldump < Formula
  desc "Dump the HCL(v2) abstract syntax tree"
  homepage "https://github.com/magodo/hcldump"
  url "https://github.com/magodo/hcldump/archive/7207c007b46d72c8f90abf4eafe271307582aa1c.tar.gz"
  version "0.0.0"
  sha256 "dd58066f20000b68599c038e90479aca2bacd0700546050d7f6eaf030e51cd22"
  # no license
  revision 1
  head "https://github.com/magodo/hcldump.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6354c73d1bbd75278ae2d113a148492002a188bea01838ea86387c455ec3da51"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f4fda856cf8ed90e79c2361641985406782f1b0f9c6e48f3a5a94dc70267a4bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f4fda856cf8ed90e79c2361641985406782f1b0f9c6e48f3a5a94dc70267a4bd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d891aad2b36c54e211504b20ec3c83dd214be545649734f974fc5a3ad93b4293"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "93fa5df7b6e2eaa804379891b320bf9d6fc61f1e98246ab6fdb4d4471286c631"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"test.hcl").write <<~HCL
        provider "aws" {
          region = "us-west-2"
      }
    HCL

    assert_match "*hcl.File", shell_output("#{bin}/hcldump #{testpath}/test.hcl")
  end
end
