class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "d1d3231a4c3cc6a44a0aeacdb8742a5697bc77e0fd8338edb91272d7baac0511"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e0ae09cb2039cc24ed0baeff2de091f759d14585cfa6a0279d1db3d5be4fdd5a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e4cf2c3dd8cbc93c8a314121e0a44a5250274ee2819efa73d74c67346af66ba0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "db7dcaf76c05c3d2397b37fab18d5bce5a8d00fffd7ee3e9b347086b6cb391e3"
    sha256 cellar: :any,                 arm64_linux:   "310d41b6c0cf6c9047c1b2302f206bcf6c9af161baa65607f06570587a831ea2"
    sha256 cellar: :any,                 x86_64_linux:  "542da48f77d7da7b69799d3d8228168568340134bc900e70b5b9c1e3479ac0a3"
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
