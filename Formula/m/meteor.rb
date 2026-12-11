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
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fe88d84c10af2bb8ff381ef9a5cd502ed27fbf44fd0f895ea966d3ddcc26a73b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fe88d84c10af2bb8ff381ef9a5cd502ed27fbf44fd0f895ea966d3ddcc26a73b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9cced4504d3d734d3c4ae629c9c5cf73cdcf038a72f13b4d4560931185f70347"
    sha256 cellar: :any,                 x86_64_linux:  "8a75953d3bdfaf1bdc849d4802858369b070fd078add82d254239ff593dfb34b"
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
