class Terradozer < Formula
  desc "Terraform destroy using state only with no *.tf files needed"
  homepage "https://github.com/chenrui333/terradozer"
  url "https://github.com/chenrui333/terradozer/archive/refs/tags/v0.3.2.tar.gz"
  sha256 "1fc5b123776e1e2b2e411e6f71355d97bb26aa6e8abe16bfe6f3c0f3da35bc93"
  license "MIT"
  head "https://github.com/chenrui333/terradozer.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0f7c01d4b0437d748d65ee632fa405e396ca16e3341410d7cb29984bc2025e73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "955be842f756da818e024463eb6668d6872ed06a71827f0cf3bdd2da0d8ffc34"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "955be842f756da818e024463eb6668d6872ed06a71827f0cf3bdd2da0d8ffc34"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6a8702715630f5e314b043d3f54c42ae3d09a68430fb74eb2605d516a5011331"
    sha256 cellar: :any,                 x86_64_linux:  "b159295abb50567bceecfca0f5e6535dd378fbadc309adcc6b5e087da08816cc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/chenrui333/terradozer/internal.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/terradozer -version")

    (testpath/"terraform.tfstate").write <<~JSON
      {
        "version": 4,
        "terraform_version": "1.9.0",
        "serial": 1,
        "lineage": "00000000-0000-0000-0000-000000000000",
        "outputs": {},
        "resources": []
      }
    JSON

    output = shell_output("#{bin}/terradozer -dry-run #{testpath}/terraform.tfstate 2>&1")
    assert_match "ALL RESOURCES HAVE ALREADY BEEN DELETED", output
  end
end
