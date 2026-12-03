class AzTui < Formula
  desc "TUI for Azure resources"
  homepage "https://github.com/IAL32/az-tui"
  url "https://github.com/IAL32/az-tui/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "da6015c53c265fd618cf461a9c84b53ec3f7c5e5db38df15df5191888483e681"
  license "MIT"
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c7b8e0d68961d4e1ca6ddd0b840f184b8fc2f95aa35690fbe41ebc8a45e06bfc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f0b8287ddad1041f3e432e84c7382abca436032e9f24b6f5732391bc6e9af4b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f0b8287ddad1041f3e432e84c7382abca436032e9f24b6f5732391bc6e9af4b1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c97f7e7293817b4fb70f592b1e2cf2a2cf3a85f6eb964cc46fd94e7eec065c22"
    sha256 cellar: :any,                 x86_64_linux:  "ad07c2a853e1ea9c7c32999fe3960a66f26b34370b754f83cd3a52770a24bea8"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/IAL32/az-tui/internal/build.Version=#{version}
      -X github.com/IAL32/az-tui/internal/build.Commit=#{tap.user}
      -X github.com/IAL32/az-tui/internal/build.Date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/az-tui"
  end

  def caveats
    <<~EOS
      az-tui shells out to the Azure CLI (`az`) at runtime. Install it with:
        brew install --cask azure-cli
        az extension add -n containerapp
    EOS
  end

  test do
    # az-tui is a TUI application
    assert_match version.to_s, shell_output("#{bin}/az-tui -version")
  end
end
