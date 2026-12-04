class Omnictl < Formula
  desc "CLI for the Sidero Omni Kubernetes management platform"
  homepage "https://omni.siderolabs.com/"
  url "https://github.com/siderolabs/omni/archive/refs/tags/v1.14.2.tar.gz"
  sha256 "36f41bed1847f23aaa40131834493f14294414f8bd19f044402c9dca19adceff"
  license "BUSL-1.1"
  head "https://github.com/siderolabs/omni.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f04745a7fea33c5c90e052b0a8a669a6808f95c7004b69e32949b470d4f268b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b9d5b293f202db6e59d690c7a3dd8e0dbc7be956f80265e0ceaebb001d81ae5b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "88c428708fa5afb6396e6900629ae299bc050870962f419699cd219a53cf87f4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2aae1c9729a8a7ae3b53cae4265367bbb28aff4bcdce9c2985455e471288690e"
    sha256 cellar: :any,                 x86_64_linux:  "b9cf8d98596b28a40c8b332b231d5c2adc059c04fd0f82423e14db7ff09cd2db"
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
