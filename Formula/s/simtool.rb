class Simtool < Formula
  desc "TUI for browsing iOS simulators, Android emulators, apps and files"
  homepage "https://github.com/azizuysal/simtool"
  url "https://github.com/azizuysal/simtool/archive/refs/tags/v1.3.4.tar.gz"
  sha256 "c5c76904dc372b3e8d7b9bc9f58d8a59605a7b27039eb5d7da6b33feadfe2378"
  license "MIT"
  head "https://github.com/azizuysal/simtool.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "02b7f16576d4cfad491eef4ad7632af53d7413cb9da3ce903e3d69a31a8529e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0485989b5f3217ac5ed5a249b7fa50e29212617b746d3aa0813a1b8951b9cfbf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0a8069ffb107c24e8b9ed26766f7c3eac65cbe9e6eb9cb1d6b8b151697f9e7cb"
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
