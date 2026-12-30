class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.27.1.tar.gz"
  sha256 "1dbc721b277ca46b3e5d10ec54c0c69c127d377a83e3f40eed6a3fc15350d525"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "99d83aa088ed43a1124ccd8588909e828a6c043c223cb8b2baebac174097b265"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ea02b63b2a8305467614bac5a743be256c76453ec8b0a7efd1387f0ad481fce0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e3dd272b6b16c31fd699a0e6471acf7ef65605262040507a0be8edc9f9706bb4"
    sha256 cellar: :any,                 arm64_linux:   "fe33416c4e67f162ba1a154800786ba5e1696448af9d557c2c638b9afb98ba44"
    sha256 cellar: :any,                 x86_64_linux:  "4aaaee8503b0a75a0d31770879f9a424dafd6d0415e45420b26a5eb33d02c4d8"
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
