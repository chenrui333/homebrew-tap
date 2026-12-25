class Terraformer < Formula
  desc "CLI tool to generate terraform files from existing infrastructure"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "6cc14f590470fc51c39736f69175361512586530bd735199c54d93f9c41d95ee"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6e19067f061e17df3da0b8a5f85e6117f64eb29a378cf1ef0dee6f6f3b16c32a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4def512cec69259322ecda8e0c2e669db85b71ff83b5878ac080b029bdf2b3fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4def512cec69259322ecda8e0c2e669db85b71ff83b5878ac080b029bdf2b3fa"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f4efff5dc29cd7f357f000c5c44ae04e392d0dd71b69afad71565a0d6f684d5e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ee0525c5c183e45887e03edf9dc6fd84ed89a2bd8f5c250a4761f5d77ed5eb19"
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
