class Terraformer < Formula
  desc "CLI tool to generate terraform files from existing infrastructure"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "16884ec14496202f235b2133a3653e4f362d400e21c2dd14f205377c59c769b2"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "03e1b5fadd087ada5ae0d1a19f36a85b67c714dc52a82ac9d43fffdbcd53f8c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4a36820a095f4167bfcfbbc264efe00c25f643434eaa40c5281860fdbf018bd5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4a36820a095f4167bfcfbbc264efe00c25f643434eaa40c5281860fdbf018bd5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a567644d4e0959191fa3521fd55a6ea17881062c7cb38493d0573a1a6c63b1c4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "a4481da6d2e66355c4bd5c529916d917642c12d9ed1b9633c8d3901c0b7ad3bf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    commit = build.head? ? Utils.git_head(buildpath) : Utils::Git.get_tar_commit_id(cached_download)
    odie "Missing Terraformer source commit" if commit.blank?

    ldflags = %W[
      -s -w
      -X github.com/chenrui333/terraformer/version.Version=#{version}
      -X github.com/chenrui333/terraformer/version.GitCommit=#{commit}
    ]
    system "go", "build", *std_go_args(ldflags:), "-tags=disable_grpc_modules,grpcnotrace"
  end

  test do
    assert_equal "Terraformer #{version}", shell_output("#{bin}/terraformer version").strip
    assert_match(/\A[0-9a-f]{40}\z/, shell_output("#{bin}/terraformer version --commit").strip)

    providers = shell_output("#{bin}/terraformer import --help")
    %w[aws azure cloudflare datadog github google helm kubernetes panos vault].each do |provider|
      assert_match(/^  #{provider}\s/, providers)
    end
    refute_match(/^  gmailfilter\s/, providers)

    services = shell_output("#{bin}/terraformer import aws list").lines.map(&:strip)
    %w[cloudfront ecs eks iam lambda lexv2models s3 vpc].each do |service|
      assert_includes services, service
    end
    refute_includes services, "lex"
  end
end
