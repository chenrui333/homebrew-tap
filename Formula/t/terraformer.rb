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
    manifest_sha256 "4085a8d837ccffaacc23a5c99c0a82c5e3cba5013aa3e58130e702f0aa7950be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0739fa297f4bef25a0f68eb2d031aec1d0bb7e2f547063134e648b3778e42581"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0739fa297f4bef25a0f68eb2d031aec1d0bb7e2f547063134e648b3778e42581"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e7f82322ed87e55cb454092b37319f0567c68001a63be6b1288953bf97b35c77"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2b14ff9f88f6a73f28a29465a8dc3a80c5cbaec61a6cd57571a3ea60204f8f82"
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
