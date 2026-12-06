class Octelium < Formula
  desc "Next-gen FOSS zero-trust platform—self-hosted VPN, ZTNA, API gateway & homelab"
  homepage "https://octelium.com/docs/octelium/latest/overview/intro"
  url "https://github.com/octelium/octelium/archive/refs/tags/v0.54.0.tar.gz"
  sha256 "06fcc95bdf97040ad68e02b9cdf6bc1f7d277b83f190b50d78938ce0d213d126"
  license "Apache-2.0"
  head "https://github.com/octelium/octelium.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8d74d00b6854fa4eb1ae2587927bbe52d8ec4bea15faaa0a616fc178ee9fbf9d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "dbf486ab939a6d9092832fc38928c728b2acc2c18a526ade0d24db2e965652a5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "dbf486ab939a6d9092832fc38928c728b2acc2c18a526ade0d24db2e965652a5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "be7b4b9423f1b447457d10bc896984e7c0b92051baac73f0d74bedf06bff3e89"
    sha256 cellar: :any,                 x86_64_linux:  "6de08f9a1763ca3c072d912c8c243acc943d7f8c665f891d69b634930165353f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/octelium/octelium/pkg/utils/ldflags.GitCommit=#{tap.user}
      -X github.com/octelium/octelium/pkg/utils/ldflags.GitTag=#{version}
      -X github.com/octelium/octelium/pkg/utils/ldflags.SemVer=#{version}
      -X github.com/octelium/octelium/pkg/utils/ldflags.GitBranch=main
    ]

    %w[octelium octeliumctl octops].each do |cli|
      system "go", "build", *std_go_args(ldflags:, output: bin/cli), "./client/#{cli}"
      generate_completions_from_executable(bin/cli, shell_parameter_format: :cobra)
    end
  end

  test do
    %w[octelium octeliumctl octops].each do |cli|
      assert_match version.to_s, shell_output("#{bin}/#{cli} version")
    end

    output = shell_output("#{bin}/octelium status 2>&1", 1)
    assert_match "Error: The Cluster domain is not set.", output

    output = shell_output("#{bin}/octops init example.com --bootstrap #{testpath}/bootstrap.yaml 2>&1", 1)
    assert_match "Please set the kubeconfig file path", output
  end
end
