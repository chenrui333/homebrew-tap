class Octelium < Formula
  desc "Next-gen FOSS zero-trust platform—self-hosted VPN, ZTNA, API gateway & homelab"
  homepage "https://octelium.com/docs/octelium/latest/overview/intro"
  url "https://github.com/octelium/octelium/archive/refs/tags/v0.55.0.tar.gz"
  sha256 "d60cda0edddc89ace18b719b75b3a75a6253fc1fb9ac502a41009bc572c1d43d"
  license "Apache-2.0"
  head "https://github.com/octelium/octelium.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bf8785a91ca54dfffa9a8d48923cebae68211475dee9fbcdb613c19953317fa5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3b37dcd09b99fa69905d9b7931e048e54abe99502730263ef5ca990121f2b23b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3b37dcd09b99fa69905d9b7931e048e54abe99502730263ef5ca990121f2b23b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6f0e4569032264a415b5ae6eb9ac54e30a4656694c711d18182ef5ce90332a0b"
    sha256 cellar: :any,                 x86_64_linux:  "b1de1a5be21a234959e6096a074ef64fc7a988e4f9ccc4af241601f31fe964a3"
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
