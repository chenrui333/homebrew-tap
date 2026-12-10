class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.21.1.tar.gz"
  sha256 "3771f04e5598e2fba69fa14eb04e85709304d1f64d6f61998bba09320da2bd53"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "71c4ac39e9c6415752969e4e6dd8e781e575dea7acde39adaa4d8aee8a3c3eb5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "65970e3ab71f782982ae927841e39f66d42b459d503ea77472b22d4ae5807a96"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "89cdb2a8125e2cea3eb4744fd760b0b0be0b7d4a5276689007d7921b5ee5c424"
    sha256 cellar: :any,                 arm64_linux:   "1f9e1b25ab9480969cdd33cb80d09c59e9a9182bd11b3b6b3e4733c99b5a1455"
    sha256 cellar: :any,                 x86_64_linux:  "73986607220854487b3388c311743a76944d2780e5182ea96942b43e58c0c18a"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/plannotator-tui")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/plannotator-tui --version")

    (testpath/"plan.md").write <<~MARKDOWN
      # Release plan

      Ship the source package.
    MARKDOWN
    system bin/"plannotator-tui", "--annotate", "plan.md", "source package", "Check the license"
    output = shell_output("#{bin}/plannotator-tui --export plan.md")
    assert_match "Check the license", output
    assert_match "source package", output
  end
end
