class Terraformer < Formula
  desc "CLI tool to generate terraform files from existing infrastructure"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "5d1dccc8c91ce5a7590cbd76e9b2d378404ad9ebaff555fb7e1c6c1602877998"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b500aa6f387bab8d21849474cf20548af9672ae2d20bd6f622f4b237936947c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "86e7e82acf9aaa3047abca0ba4efabf6b6cb76f677e27027c4b73f2d258149bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "86e7e82acf9aaa3047abca0ba4efabf6b6cb76f677e27027c4b73f2d258149bd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d7cfc507b23e0ea64bdd5111748ae0ec81dcd4ebb98a5d22d61d78d50253e9fb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "44f8d32a06b2b8793a9813e49738a3194ebd6022f91e443f484a683d1bdc37e2"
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
    system "go", "build", *std_go_args(ldflags:), "-tags=disable_grpc_modules"
  end

  test do
    assert_equal "Terraformer #{version}", shell_output("#{bin}/terraformer version").strip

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
