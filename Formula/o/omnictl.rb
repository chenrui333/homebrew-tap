class Omnictl < Formula
  desc "CLI for the Sidero Omni Kubernetes management platform"
  homepage "https://omni.siderolabs.com/"
  url "https://github.com/siderolabs/omni/archive/refs/tags/v1.15.2.tar.gz"
  sha256 "6cd425503c5bd61d1cc0b643341c61ae116e5a8adc59c7baf4baf401fd2bb476"
  license "BUSL-1.1"
  head "https://github.com/siderolabs/omni.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "10f237a77aaa4489325ee5985e98faf3ef9c7bf6e20e95bed7f4b494987982c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c9f06c5f2a36acaf51277480b6aabf377d2526c05717e49b1e02a538f1be5e07"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "dc236eb87fd5fd9755dc58233a1ecaebde26fe8c23766afaf6f66b7a11cb55e5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9a5078ab833e4dc825fe626de6b4b375281f708f68cdba675aac114d7b19d3cc"
    sha256 cellar: :any,                 x86_64_linux:  "8f51f40b1717a70f9fde692acf243c7efebcaf2fb43d7fe4e1da3c0f8dc4e7dc"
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
