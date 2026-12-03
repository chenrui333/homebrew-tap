class Tftargets < Formula
  desc "Analyze Terraform configs to find directories affected by Git changes"
  homepage "https://github.com/takaishi/tftargets"
  url "https://github.com/takaishi/tftargets/archive/refs/tags/v0.0.11.tar.gz"
  sha256 "c7238483fd72bbfb760ffa72ca496500717abd323cc8c74af59cb429bf29f4d4"
  license "MIT"
  revision 1
  head "https://github.com/takaishi/tftargets.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cde4918a32b498a9693674d0d8f6d5ec98f897a4b7fbc6b015823159a45bd58c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "387ea676d505533b37856c14d1c39f541ce81d77001fb8822a791677fdc0d4f5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "387ea676d505533b37856c14d1c39f541ce81d77001fb8822a791677fdc0d4f5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9f20e0b4da20ddbaea1b204246e819050cc688d2b2e1546a50e11b4a6de043db"
    sha256 cellar: :any,                 x86_64_linux:  "1222fb6bf2902285cb8ac81f99fd872f6d586dbdcf2a1f690467889f7f54fac6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/takaishi/tftargets.Version=#{version}
      -X github.com/takaishi/tftargets.Revision=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/tftargets"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tftargets --version")

    terraform_block = <<~HCL
      terraform {
        required_version = ">= 1.0"
      }
    HCL
    (testpath/"envs/dev/main.tf").write terraform_block
    (testpath/"envs/prod/main.tf").write terraform_block

    system "git", "init"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "test@brew.sh"
    system "git", "add", "envs"
    system "git", "commit", "-m", "init"
    (testpath/"envs/dev/main.tf").append_lines "# changed"

    assert_equal '["envs/dev"]', shell_output("#{bin}/tftargets --base-commit-sha HEAD")
  end
end
