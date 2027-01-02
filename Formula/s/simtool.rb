class Simtool < Formula
  desc "TUI for browsing iOS simulators, Android emulators, apps and files"
  homepage "https://github.com/azizuysal/simtool"
  url "https://github.com/azizuysal/simtool/archive/refs/tags/v1.3.5.tar.gz"
  sha256 "e032687c30b44a9b638751e804efa73e3b5c5a397a999f0964174b3df27d1c30"
  license "MIT"
  head "https://github.com/azizuysal/simtool.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5ea39a1b75dd58f991ffbb39e7f3a9131d96cc52432c7c0c823665fcab87c5dd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7bc5c7a57fc4e56677d56d2178d19486bc259f564513340b7a7c6dad8cec55e7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "031f9140e3eaebb8b28bf4be4fd8b319925ea567724a262d7f20df10b832bdc4"
  end

  depends_on "go" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/simtool"
  end

  test do
    # Skip the terminal background color query
    ENV["SIMTOOL_THEME_MODE"] = "dark"

    assert_match version.to_s, shell_output("#{bin}/simtool --version")

    system bin/"simtool", "--generate-config"
    assert_match 'dark_theme = "github-dark"', (testpath/".config/simtool/config.example.toml").read

    output = shell_output("#{bin}/simtool --platform invalid 2>&1", 1)
    assert_match 'invalid platform "invalid": use all, ios or android', output
  end
end
