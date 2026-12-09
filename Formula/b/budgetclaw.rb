class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.147.tar.gz"
  sha256 "2f42045999b5117364bd4a00d42a6f340d69a66ecf4930deb5386ebaadae1375"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3c9ca11de135ebd3a4d2177d38180a7439494e829480fbc62e85fb5dde5e822e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "271a7db1b015eac8528fe249f0a3325e1ee606fb59693c3a04ba0f3662b72236"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0a56f08cff16911ab096254e6e28e007b31eef6aa22ce735f7e822b6bc7a8840"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1e60157f489898ce26a50c564711d810832ac20d4f1260e33deefe09286c2621"
    sha256 cellar: :any,                 x86_64_linux:  "ecea43bd215e99e611043d929cf09ed53856ca1ac4704b467639f19d2b7f2007"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/RoninForge/budgetclaw/internal/version.version=#{version}
      -X github.com/RoninForge/budgetclaw/internal/version.commit=HEAD
      -X github.com/RoninForge/budgetclaw/internal/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/budgetclaw"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/budgetclaw version")
    assert_match "No activity tracked yet", shell_output("#{bin}/budgetclaw status")
  end
end
