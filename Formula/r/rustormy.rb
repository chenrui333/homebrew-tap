class Rustormy < Formula
  desc "Minimal neofetch-like weather CLI"
  homepage "https://github.com/Tairesh/rustormy"
  url "https://github.com/Tairesh/rustormy/archive/refs/tags/v0.5.3.tar.gz"
  sha256 "5b0f455259d62f824f4f0b07de4fd524e3f972a63fee383dcd91adb0c59a2b67"
  license "MIT"
  revision 1
  head "https://github.com/Tairesh/rustormy.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cabef7bd41d810d964c627ce407a162c48b229cb5040bb8ed6a2bd57500f7ee7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "dbc2a0642ee52bb218877d97e20c8a487675dfaca2744e661b43b187e3e702cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "10651f58d9e7b05e2cf2cde5f26f85e364e6f867e0a4c6e25429664dd2e2d3b5"
    sha256 cellar: :any,                 arm64_linux:   "c0e1b3324ba7c246a752b423ebfb716f98131c90030ec3349b21a1a15f5c5008"
    sha256 cellar: :any,                 x86_64_linux:  "45ddbe8175dccbc2a1b684f8d477e99a49bfd777f48fe2e36ef378508de9c838"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rustormy --version")
    assert_match "Cache cleared successfully.", shell_output("#{bin}/rustormy --clear-cache")
  end
end
