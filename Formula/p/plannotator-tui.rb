class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "3cd8531c8cb977984b1f97917aa879dca115dfbdde6091c6571e928f5bf41679"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5343193356a1683c9556cd80ad12c4127acb5dece7ac57258d8dc81583a85026"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b8bdc0a4a6b88daa3831b95b7d4a6aab95f0404a6b3cd433c700f745ce089d61"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a88a7cd1943102d091e43679499c818534967eef6300f7fd4f153281dbeb1290"
    sha256 cellar: :any,                 arm64_linux:   "eef1d919e67e160cd468d0ad381c1d1482b8c693d94ace7e927850a6e79af9d2"
    sha256 cellar: :any,                 x86_64_linux:  "ea4c77ba83a7d549acbfb11da6df7b50ab8634478a670ecac5d090f9976c518d"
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
