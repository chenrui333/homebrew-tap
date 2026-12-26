class Terraformer < Formula
  desc "CLI tool to generate terraform files from existing infrastructure"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "6eb3bd10c5319655bc45d625e84fad494ceec7e7d228bc248daf5b1bf107d775"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e39fdda4bdd36ffafa04a2bbb8d074e0c8635ef2659579bc51b26c079160b9b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "41dc1bc2c4043aae72cdec755a60664fead9dd83405bd960c753c2f8c1514c01"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "41dc1bc2c4043aae72cdec755a60664fead9dd83405bd960c753c2f8c1514c01"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4f3c554ac73e5eac51ae4903a52cd7082bb8cd9514d8c165112c610d76c0d346"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b65a7c1df3916c14398a6fde5bc06c123073c6e85d429357b9e69d905bd2706a"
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

    (testpath/"objects.json").write <<~JSON
      {"apiVersion":"v1","kind":"List","items":[
        {"apiVersion":"v1","kind":"Secret","metadata":{"name":"sample","namespace":"default"},
         "data":{"key":"cHJpdmF0ZQ=="}}]}
    JSON
    inventory = shell_output("#{bin}/terraformer inventory kubernetes --file objects.json")
    assert_equal "sample", JSON.parse(inventory).fetch("resources").first.fetch("name")
    refute_match "cHJpdmF0ZQ==", inventory

    (testpath/"network.json").write <<~JSON
      {"version":1,"provider":"aws","account":"111111111111","region":"us-east-1","collections":[
        {"type":"aws_vpc","status":"complete","resources":[{"id":"vpc-12345678","ownership":"account",
         "evidence":["caller-account"],"config":{"cidr":"10.0.0.0/16","tenancy":"default"}}]}]}
    JSON
    (testpath/"empty.tfstate").write '{"version":4,"resources":[]}'
    review = shell_output("#{bin}/terraformer adopt --inventory network.json --state empty.tfstate " \
                          "--bind 1:aws:111111111111:us-east-1 --format json --detailed-exitcode", 2)
    assert_equal "unmanaged", JSON.parse(review).fetch("findings").first.fetch("status")
    comparison = shell_output("#{bin}/terraformer compare network.json network.json --json --detailed-exitcode")
    assert_equal 1, JSON.parse(comparison).fetch("compared")
    assert_empty JSON.parse(comparison).fetch("findings")

    graph = JSON.parse(shell_output("#{bin}/terraformer graph --inventory network.json"))
    assert_equal "aws/111111111111/us-east-1/aws_vpc/vpc-12345678", graph.fetch("nodes").first.fetch("key")

    migration = shell_output("#{bin}/terraformer migration-review --source network.json " \
                             "--destination network.json --format json --detailed-exitcode", 3)
    assert_includes JSON.parse(migration).fetch("reasons"), "state_not_supplied"
    refute_match "vpc-12345678", migration
  end
end
