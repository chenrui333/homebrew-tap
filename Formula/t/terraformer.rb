class Terraformer < Formula
  desc "CLI tool to generate terraform files from existing infrastructure"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "8305a9a2acead65a325949aaf42913318bed3fbd2c10ffded1b43c70db42596a"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0287bd2b17e4f65b7c0ece796cb00d157e4e2f678cb762a1979b95abe652ddc6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3f9b1d35de4e21d09b05954ffb6591701a19ffa4bc10fc69199eaaed19b8bfce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3f9b1d35de4e21d09b05954ffb6591701a19ffa4bc10fc69199eaaed19b8bfce"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6d1709c4dac9d5a0f5626528b42d8b70be8f4df1647c90859b4564c6bd07cc60"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7cfde7636fbd7e8668d864f6c061ba6f0175aea6c3730ebe1797c3840e34e7f1"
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
    system "go", "build", *std_go_args(ldflags:), "-tags=disable_grpc_modules,grpcnotrace,validator_novalidatefn"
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
         "evidence":["caller-account"],"config":{"cidr":"10.0.0.0/16","tenancy":"default","secondary_cidrs":"(not set)"}}]}]}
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

    # A mapped review of both sides, a recorded decision and the change between them.
    west = { "111111111111" => "222222222222", "us-east-1" => "us-west-2", "vpc-12345678" => "vpc-87654321" }
    (testpath/"west.json").write (testpath/"network.json").read.gsub(Regexp.union(west.keys), west)
    { "east" => "vpc-12345678", "west" => "vpc-87654321" }.each do |side, id|
      (testpath/"#{side}.tfstate").write JSON.generate(
        version: 4, serial: 1, lineage: side,
        resources: [{ mode: "managed", type: "aws_vpc", name: "main",
                      provider: 'provider["registry.terraform.io/hashicorp/aws"]',
                      instances: [{ attributes: { id: } }] }]
      )
    end
    (testpath/"pairs.json").write <<~JSON
      {"left":{"account":"111111111111","region":"us-east-1"},"right":{"account":"222222222222","region":"us-west-2"},
       "pairs":[{"logical_id":"network","type":"aws_vpc","left":"vpc-12345678","right":"vpc-87654321"}]}
    JSON
    (testpath/"policy.json").write <<~JSON
      {"version":1,"declarations":[{"side":"source","partition":"aws",
       "key":"aws/111111111111/us-east-1/aws_vpc/vpc-12345678","classification":"shared_network",
       "reason":"Still in use","owner":"network-team","expires":"2099-12-31"}]}
    JSON
    bilateral = "#{bin}/terraformer migration-review --source network.json --destination west.json " \
                "--mapping pairs.json --state east.tfstate --bind 1:aws:111111111111:us-east-1 " \
                "--destination-state west.tfstate --destination-bind 1:aws:222222222222:us-west-2 --format json"
    assert_empty JSON.parse(shell_output("#{bilateral} --detailed-exitcode")).fetch("reasons")
    retained = shell_output("#{bilateral} --policy policy.json --detailed-exitcode", 6)
    assert_equal ["policy_active"], JSON.parse(retained).fetch("reasons")
    refute_match(/vpc-12345678|network-team/, retained)

    (testpath/"before.json").write shell_output("#{bilateral} --show-identities")
    (testpath/"after.json").write shell_output("#{bilateral} --policy policy.json --show-identities")
    diff = "#{bin}/terraformer migration-diff --before before.json --after after.json --detailed-exitcode"
    changes = JSON.parse(shell_output(diff, 3)).fetch("events").map { |event| event.fetch("kind") }
    assert_includes changes, "policy_changed"
    assert_includes changes, "freshness_unverified"

    # One redacted verdict for CI. A gate without enough evidence must fail.
    (testpath/"assess.json").write JSON.generate(
      version: 1, mapping: "pairs.json",
      source: { inventory: "network.json", states: ["east.tfstate"], bindings: ["1:aws:111111111111:us-east-1"] },
      destination: { inventory: "west.json", states: ["west.tfstate"], bindings: ["1:aws:222222222222:us-west-2"] }
    )
    assess = "#{bin}/terraformer assess --manifest assess.json"
    verdict = shell_output("#{assess} --fail-on blockers --private-report private.json")
    assert_equal "review", JSON.parse(verdict).fetch("readiness")
    assert_equal 1, JSON.parse(verdict).dig("plan", "now", "destination_owned")
    assert_equal 0600, (testpath/"private.json").stat.mode & 0777
    stale = shell_output("#{assess} --max-age 24h --fail-on stale-evidence", 7)
    assert_equal "incomplete", JSON.parse(stale).fetch("readiness")
    page = shell_output("#{assess} --format html")
    assert_match "<!doctype html>", page
    refute_match(/111111111111|vpc-12345678|east\.tfstate/, verdict + stale + page)

    # Two states that own one resource block the move. A broken manifest is an error.
    (testpath/"other.tfstate").write (testpath/"east.tfstate").read.sub('"lineage":"east"', '"lineage":"other"')
    blocked = JSON.parse((testpath/"assess.json").read)
    blocked["source"].merge!("states"   => ["east.tfstate", "other.tfstate"],
                             "bindings" => ["1:aws:111111111111:us-east-1", "2:aws:111111111111:us-east-1"])
    (testpath/"blocked.json").write JSON.generate(blocked)
    verdict = shell_output("#{bin}/terraformer assess --manifest blocked.json --fail-on blockers", 7)
    assert_equal "blocked", JSON.parse(verdict).fetch("readiness")
    (testpath/"broken.json").write "{"
    assert_match "manifest", shell_output("#{bin}/terraformer assess --manifest broken.json 2>&1", 1)

    # An import without credentials fails. Its report says so and names no profile.
    shell_output("#{bin}/terraformer import aws --resources=vpc --regions=us-east-1 --profile=absent-profile " \
                 "--strict --report-format=outcome --report=outcome.json 2>&1", 1)
    outcome = (testpath/"outcome.json").read
    refute JSON.parse(outcome).fetch("complete")
    refute JSON.parse(outcome).fetch("published")
    refute_match "absent-profile", outcome
    refute_path_exists testpath/"generated"
  end
end
