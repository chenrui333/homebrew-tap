class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.134.tar.gz"
  sha256 "118282c20ba3da2600dd0e45913ba607f287d5e3fef3ae9c28771968a744350e"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0857c66204a183b7bd49834fee4e76c98eb6065ac05303c7545f432ef2706504"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d201041ec62660b5513268c2f125c3ff77b51d50588967b06ca344cd33b50fda"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5aeeb2e2dd6e7bf75201f63736c72868d18860fd79de986d2a05c6c38ef344d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "13d47c5d4b9c09dea170cdb53a7b0a7c8f58120751783acad569c391f34366be"
    sha256 cellar: :any,                 x86_64_linux:  "a4ecd6c37941eab2c005c91355b2f03b3b22c0382326c28cc43e5a4e8110a0e0"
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
