class Panix < Formula
  desc "Deploy Nix configurations across machines"
  homepage "https://github.com/mihakrumpestar/panix"
  url "https://github.com/mihakrumpestar/panix/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "27129f53ee395dcf599e6494e4eb91e2f6f2754ffea012b8b6aab65b15ea0058"
  license "AGPL-3.0-only"
  head "https://github.com/mihakrumpestar/panix.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2958d3290aaeb3db6b0f6cd5d32beab9adc240ed86691cb7906cd20e214b4bda"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7e439ca0ea46f410aa17e93672828980bedc68dd1fa08aaa473089b79829de12"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7e439ca0ea46f410aa17e93672828980bedc68dd1fa08aaa473089b79829de12"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9d1c382b7cc6ee353bec14f8ca795b5ff8e91cdb42e0ed2a4cd36584e6d25f8b"
    sha256 cellar: :any,                 x86_64_linux:  "2f321ec0ab5e45406abf3b406633d19e246eb503a42d7ce4ed895dd2913d70be"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/panix"
    generate_completions_from_executable(bin/"panix", "completion", "--code")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/panix --version")
    system bin/"panix", "init", "--output", "fleet.nix"
    assert_match "fleet.my-infra", (testpath/"fleet.nix").read
    output = shell_output("#{bin}/panix init --output fleet.nix 2>&1", 1)
    assert_match "file fleet.nix already exists", output
  end
end
