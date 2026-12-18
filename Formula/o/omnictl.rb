class Omnictl < Formula
  desc "CLI for the Sidero Omni Kubernetes management platform"
  homepage "https://omni.siderolabs.com/"
  url "https://github.com/siderolabs/omni/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "e79c373b6c3a50fb155d3f888ebd1400fc287e069ba821afe0fba2c4e251f9cb"
  license "BUSL-1.1"
  head "https://github.com/siderolabs/omni.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1e70a18e77d3099af1a16e48a2459d90905f3e2118200a1d19ab5c4db90c965c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2b1f77b13e45b13585838c8c046b0be14df03f52a895930256b1481f04656432"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "336c77ff8adf2d5feb25eed16171bc3942afbb20827d355ea99a0fe673530951"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b73a499241f5233f02f21642e7a8f0dbb483f4198d2027a37d0569d92653b81e"
    sha256 cellar: :any,                 x86_64_linux:  "f17f32e6d3ea94189765ad3cf7654d892a52552907b3043be68985f9859e500f"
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
