class TerraformerReview < Formula
  desc "Review AWS inventories and Terraform state snapshots offline"
  homepage "https://github.com/chenrui333/terraformer"
  url "https://github.com/chenrui333/terraformer/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "e553f619e34416f76e1a9806098d577b3e571ef333208b76c99189786174e544"
  license "Apache-2.0"
  head "https://github.com/chenrui333/terraformer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "17e545434ae27277d8b9a3883db243b9f5c1b5cc4432c377f2e0cc22bcdf9331"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6cd91481f421943a00760c264af9edfec240f13418ab60db45fad3d645845a9d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6cd91481f421943a00760c264af9edfec240f13418ab60db45fad3d645845a9d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "92ab194f2f5dff7753a82d7908cb060f1bd49fd78ae5e3358e566ca197213725"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "a970a0c30cf26facc4d0433d5aa03f806b2286340039a4a7bca153be935c56c6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    # Load only this command's modules, not every cloud SDK in go.mod.
    system "go", "list", "-deps", "./cmd/review"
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
    system "go", "build", *std_go_args(ldflags:), "./cmd/review"
    generate_completions_from_executable(bin/"terraformer-review", shell_parameter_format: :cobra)
  end

  test do
    review = bin/"terraformer-review"
    assert_equal "Terraformer #{version}", shell_output("#{review} version").strip
    assert_match(/\A[0-9a-f]{40}\z/, shell_output("#{review} version --commit").strip)
    assert_match "unknown command", shell_output("#{review} import 2>&1", 1)

    (testpath/"network.json").write <<~JSON
      {"version":1,"provider":"aws","account":"111111111111","region":"us-east-1","collections":[
        {"type":"aws_vpc","status":"complete","resources":[{"id":"vpc-12345678","ownership":"account",
         "evidence":["caller-account"],"config":{"cidr":"10.0.0.0/16","tenancy":"default"}}]},
        {"type":"aws_subnet","status":"complete","resources":[{"id":"subnet-12345678","ownership":"account",
         "evidence":["caller-account"],"dependencies":["vpc-12345678"],
         "config":{"cidr":"10.0.1.0/24","vpc_id":"vpc-12345678"}}]}]}
    JSON
    (testpath/"empty.tfstate").write '{"version":4,"resources":[]}'
    adopt = shell_output("#{review} adopt --inventory network.json --state empty.tfstate " \
                         "--bind 1:aws:111111111111:us-east-1 --format json --detailed-exitcode", 2)
    assert_equal "unmanaged", JSON.parse(adopt).fetch("findings").first.fetch("status")

    # A failed gate exits 7, prints no identity and keeps the owner-only private report.
    (testpath/"review.json").write <<~JSON
      {"version":1,"source":{"inventory":"network.json"},"destination":{"inventory":"network.json"}}
    JSON
    assess = "#{review} assess --manifest review.json --private-report private.json"
    verdict = shell_output("#{assess} --fail-on incomplete-evidence", 7)
    assert_equal "fail", JSON.parse(verdict).fetch("gates").first.fetch("result")
    refute_match "vpc-12345678", verdict

    # The subnet follows its network, and nothing replaces the source yet.
    plan = JSON.parse(verdict).fetch("plan")
    assert_equal(%w[aws_vpc aws_subnet], plan.fetch("waves").map { |wave| wave.fetch("types").first.fetch("type") })
    assert_includes plan.fetch("retirement_blockers").map { |blocker| blocker.fetch("reason") }, "no_replacement"
    page = shell_output("#{review} assess --manifest review.json --format html")
    assert_match "<!doctype html>", page
    refute_match(/111111111111|(?:vpc|subnet)-12345678/, page)
    assert_match "--fail-on", shell_output("#{review} assess --manifest review.json --fail-on nonsense 2>&1", 1)

    private_report = testpath/"private.json"
    assert_equal 0600, private_report.stat.mode & 0777
    assert_match "vpc-12345678", private_report.read
    assert_match "already exists", shell_output("#{assess} 2>&1", 1)

    # A report that cannot be created leaves nothing behind.
    shell_output("#{review} assess --manifest missing.json --private-report other.json 2>&1", 1)
    refute_path_exists testpath/"other.json"

    # Newer output has the same network at another address. The report counts it and names nothing.
    %w[old new].each do |side|
      (testpath/side/"terraform.tfstate").write JSON.generate(
        version: 4, serial: 1, lineage: "east",
        resources: [{ mode: "managed", type: "aws_vpc", name: "tfer--#{side}",
                      provider: 'provider["registry.terraform.io/hashicorp/aws"]',
                      instances: [{ attributes: { id: "vpc-12345678" } }] }]
      )
      (testpath/side/"vpc.tf").write <<~HCL
        resource "aws_vpc" "tfer--#{side}" {
          cidr_block = "10.0.0.0/16"
        }
      HCL
    end
    upgrade = "#{review} upgrade-review --old old --new new"
    report = shell_output("#{upgrade} --private-report addresses.json --detailed-exitcode", 2)
    assert_equal(["changed-address"], JSON.parse(report).dig("inferred", "findings").map { |item| item["code"] })
    page = shell_output("#{upgrade} --format markdown")
    assert_match "| changed-address | replace | aws_vpc |", page
    refute_match(/tfer--|vpc-12345678|10\.0\.0\.0/, report + page)
    assert_match "aws_vpc.tfer--new", (testpath/"addresses.json").read
    assert_equal 0600, (testpath/"addresses.json").stat.mode & 0777

    # An interrupted import makes the evidence incomplete.
    (testpath/"new/.terraformer-publish").mkpath
    gaps = JSON.parse(shell_output("#{upgrade} --detailed-exitcode", 3)).fetch("incomplete_evidence")
    assert_equal(["interrupted-publication"], gaps.map { |gap| gap["code"] })

    # A later complete scan shows that the drift is solved. After that, a partial scan proves nothing.
    west = { "111111111111" => "222222222222", "vpc-12345678" => "vpc-87654321" }
    owner = (testpath/"old/terraform.tfstate").read
    (testpath/"west.tfstate").write owner.gsub(Regexp.union(west.keys), west).sub('"east"', '"west"')
    (testpath/"pairs.json").write <<~JSON
      {"left":{"account":"111111111111","region":"us-east-1"},"right":{"account":"222222222222","region":"us-east-1"},
       "pairs":[{"logical_id":"network","type":"aws_vpc","left":"vpc-12345678","right":"vpc-87654321"}]}
    JSON
    follow = lambda do |month, cidr, status, earlier = {}|
      scan = <<~JSON
        {"version":2,"provider":"aws","account":"111111111111","region":"us-east-1",
         "provenance":{"partition":"aws","endpoint_region":"us-east-1","terraformer_version":"0.23.0",
          "started_at":"2026-#{month}-01T10:00:00Z","completed_at":"2026-#{month}-01T10:05:00Z",
          "selected_types":["aws_vpc"],"read_permissions":{"aws_vpc":"ec2:DescribeVpcs"}},
         "collections":[{"type":"aws_vpc","status":"complete","permission":"ec2:DescribeVpcs","resources":[
          {"id":"vpc-12345678","ownership":"account","evidence":["caller-account"],
           "config":{"cidr":"10.0.0.0/16","tenancy":"default","secondary_cidrs":"(not set)"}}]}]}
      JSON
      (testpath/"east-#{month}.json").write scan
      (testpath/"west-#{month}.json").write scan.gsub(Regexp.union(west.keys), west)
                                                .sub("10.0.0.0/16", cidr).sub('"complete"', "\"#{status}\"")
      (testpath/"manifest-#{month}.json").write JSON.generate(
        version: 1, mapping: "pairs.json", **earlier,
        source:      { inventory: "east-#{month}.json", states: ["old/terraform.tfstate"],
                       bindings: ["1:aws:111111111111:us-east-1"] },
        destination: { inventory: "west-#{month}.json", states: ["west.tfstate"],
                       bindings: ["1:aws:222222222222:us-east-1"] }
      )
      verdict = shell_output("#{review} assess --manifest manifest-#{month}.json --private-report #{month}.json")
      refute_match(/111111111111|222222222222|vpc-\d/, verdict)
      JSON.parse(verdict).dig("progress", "findings").to_a.to_h { |item| item.values_at("reason", "state") }
    end
    follow.call("01", "10.9.0.0/16", "complete")
    solved = follow.call("02", "10.0.0.0/16", "complete", previous: "01.json")
    assert_equal({ "configuration_drift" => "solved" }, solved)
    partial = follow.call("03", "10.0.0.0/16", "incomplete", previous: "02.json", history: ["01.json"])
    assert_equal({ "configuration_drift" => "unverified", "insufficient_discovery" => "new" }, partial)
  end
end
