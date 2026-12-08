class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "df66c7d03ad21132c2f5e1df5637841a5b6646bc05e7f7208037c9eef54432be"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4d83aeeee8054467bd5cce0683e5370c1c2f3aa59c00b5d3a490f6e270cfec87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a3c6ea08128842a39e1462573b91a045206a968e0c5b4cc151068cac34c465ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8b153e47bb836fe90ca8180e0145f2194d4e967a3f834d4aff39588d7a8d3221"
    sha256 cellar: :any,                 arm64_linux:   "1c2ed8cd6504665e4b153a9d8b6c28d23ca0fcaa071640307799e2bc278cec90"
    sha256 cellar: :any,                 x86_64_linux:  "75c174d5bd56c1fb70a73504511922a878d5caee757ead7e0ec30233c69f4ecb"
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
