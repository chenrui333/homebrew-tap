# framework: bubbles
class Meteor < Formula
  desc "Highly configurable CLI tool for writing conventional commits"
  homepage "https://github.com/stefanlogue/meteor"
  url "https://github.com/stefanlogue/meteor/archive/refs/tags/v0.33.0.tar.gz"
  sha256 "b216b04a3dbc2281f77ebbec09bdf47e084de8f12e1814b70cb6221c4d74fee9"
  license "MIT"
  head "https://github.com/stefanlogue/meteor.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6eba1d580366699cc09b0308b4e458371f97aaf59d4e0e00605d79672e2a9e78"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "87ada842f33d3b1d30ae7a065bf0c0e6a994a0124ce947c094ea99a81e4e5d58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "87ada842f33d3b1d30ae7a065bf0c0e6a994a0124ce947c094ea99a81e4e5d58"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "fd0c75e06c2aba37af707342158f024981ce2e3ff0a913b48f606087f8083425"
    sha256 cellar: :any,                 x86_64_linux:  "0ecea75284acd20ace18507ee72230c62228411f195e5c83af2fb5c061c2e1ca"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/meteor --version")

    system "git", "init"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "test@brew.sh"

    system bin/"meteor", "--type", "feat", "--scope", "cli", "--message", "add login", "--", "--allow-empty"
    assert_equal "feat(cli): add login", shell_output("git log -1 --format=%s").chomp
  end
end
