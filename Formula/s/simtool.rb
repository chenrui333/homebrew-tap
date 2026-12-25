class Simtool < Formula
  desc "TUI for browsing iOS simulators, Android emulators, apps and files"
  homepage "https://github.com/azizuysal/simtool"
  url "https://github.com/azizuysal/simtool/archive/refs/tags/v1.3.4.tar.gz"
  sha256 "c5c76904dc372b3e8d7b9bc9f58d8a59605a7b27039eb5d7da6b33feadfe2378"
  license "MIT"
  head "https://github.com/azizuysal/simtool.git", branch: "main"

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
