class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "3cd8531c8cb977984b1f97917aa879dca115dfbdde6091c6571e928f5bf41679"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c3af1e19781f2c3cebf685c9555440d0b794298ed3f81bef829bc8c2afdf15f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "58797b78f3290ed06231e1c66bb341867a250588b56bcac9583e098be4f3097d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "12d1b013da74ac7ca67303eef03b192432cbe1fbaeaecb8533dcdc5ad01a468a"
    sha256 cellar: :any,                 arm64_linux:   "1f1633b401bbb3b335c77bf24b017821957f46062a28e04226d3715819a3809e"
    sha256 cellar: :any,                 x86_64_linux:  "e004c1ee3ba16715d902c9ab00f8c0b7ae8ac68cb75e03d1b318909bc27e7195"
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
