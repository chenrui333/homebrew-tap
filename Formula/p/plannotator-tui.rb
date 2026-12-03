class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "9a0ffc2cae2fe1f8d3410b009eec88a01dbadb4ce33e45a2cf79e719b7b3bc96"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ceaa4318204848b70e9727d64352c56d6cdab08792169ed4a9c8dd6ac2e8c761"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "eee515271852e993606fbc2904b634f0fc23e1686f808d4851e749dbb93d340b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5066ef18124a2a6497d2a90814be4324b479eee5e1715cafd8345cbf91534b9a"
    sha256 cellar: :any,                 arm64_linux:   "682c626534a5d113351931c8a1b1a47e307b738acbc7ff19fdf6a99a3fe5ac5a"
    sha256 cellar: :any,                 x86_64_linux:  "f25d79330fbfbdfccc497ba2aa6e07b9038ef9b5efea605227069e2b69102f26"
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
