class TerraformerReview < Formula
  desc "Review AWS inventories and Terraform state snapshots offline"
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
    manifest_sha256 "70d769e9bb3441ceae52a0694963f3735363fb08e823782c49b473570429ca0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e6d566d82091c332262f9620f68106a966241681c932c6c68d715640f6a9da0d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e6d566d82091c332262f9620f68106a966241681c932c6c68d715640f6a9da0d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "73acee06d9152c018bbf4a183e059f4a42d67329b45634023f229b12c7db2d68"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3e2defedead5f9593e47381eeb919f8970f155ae9928c50a03bdb3b1e986e83c"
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
  end
end
