class Omnictl < Formula
  desc "CLI for the Sidero Omni Kubernetes management platform"
  homepage "https://omni.siderolabs.com/"
  url "https://github.com/siderolabs/omni/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "c9964a909639187c723ab7dc23100345b7d82a9e2808fc880c2e66b0bf73bcc5"
  license "BUSL-1.1"
  head "https://github.com/siderolabs/omni.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "23eb4fe9bccff38fd90201854e648434ac697a7a86622b4d013cab7190717833"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3834b233cf89e4bbca55b965e372de5d853604fc88771e19258c5d051ade5e1f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fe74592140e97103832fc86e1451470f1afd3b00796b2cd26f72697c4509ebdd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "dbcd1d9620ac8c80bbaca6610fada506f9db3414590bda85e75bb514c99d6f0f"
    sha256 cellar: :any,                 x86_64_linux:  "95d3a749536370373e81ca98489c4a52f5d10db4c12ed01cce930a132e2da449"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/omnictl"

    generate_completions_from_executable(bin/"omnictl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/omnictl --version")

    system bin/"omnictl", "config", "new"
    assert_match "Current context: default", shell_output("#{bin}/omnictl config info")

    system bin/"omnictl", "config", "add", "staging", "--url", "https://omni.example.com"
    system bin/"omnictl", "config", "context", "staging"
    assert_match "Current context: staging", shell_output("#{bin}/omnictl config info")
    assert_match %r{\*\s+staging\s+https://omni\.example\.com}, shell_output("#{bin}/omnictl config contexts")
  end
end
