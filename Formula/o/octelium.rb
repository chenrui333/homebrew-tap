class Octelium < Formula
  desc "Next-gen FOSS zero-trust platform—self-hosted VPN, ZTNA, API gateway & homelab"
  homepage "https://octelium.com/docs/octelium/latest/overview/intro"
  url "https://github.com/octelium/octelium/archive/refs/tags/v0.55.0.tar.gz"
  sha256 "d60cda0edddc89ace18b719b75b3a75a6253fc1fb9ac502a41009bc572c1d43d"
  license "Apache-2.0"
  head "https://github.com/octelium/octelium.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f1aae990e9278227c95c0ec3ecb22aec6e8b3d93316db4b6a52b80cb791e30b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d36b3295c9cc62e40db4844566bc2d79e67a5f2235091cd61d065bf0812442b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d36b3295c9cc62e40db4844566bc2d79e67a5f2235091cd61d065bf0812442b0"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "cb244d57c622f9c84023cf6ddf65b0bf54d8edd711aa4794fad69738ebea98bf"
    sha256 cellar: :any,                 x86_64_linux:  "eb1e1cdb526dc357d1392e45995164dc78d0585e8d34391440f67a5920c7e9c9"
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
