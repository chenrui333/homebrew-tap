class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "9aa245c3219afd988eb78fc576618a1d33f46c0801ededefa2f558401c116263"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0b55e66e73b0b012a2b54d2a6ba90d3e830cc60a466cb7fbc957ff7bf26badff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1043d216777a14f71d60f0d061221a56e4621435246cadbd61667e4b891550ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7d3f9a0c0bb6822fb5b3e06e838097020b4dd08532688c39e5f924de7c4e8b79"
    sha256 cellar: :any,                 arm64_linux:   "81296c87a5cad439d40415ccc16e677b714c2054d3058549338a03d6215638c5"
    sha256 cellar: :any,                 x86_64_linux:  "005a4f4bc6acf0c5323745584a1a0c5fc0fbfc89498113c72a1e5adf53b41563"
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
