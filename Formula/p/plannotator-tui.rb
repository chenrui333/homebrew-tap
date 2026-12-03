class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "9130510ce010defa5714aaf5d09743cc5eb625bb97f97e062c7417552a68d8b0"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fb2d0c9742ec31f1683ec76ade68457e55a75d8fcc28be65c781f5958d932f7c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c808b2b34d29f526f9b94b7b60d459ef742d493721ebe97ce4f537f1f7e41f5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e22ffc38a25d1673f06299d62a837b23e4fc465e287e29b9ebf8c3d7e3375656"
    sha256 cellar: :any,                 arm64_linux:   "09622ea23633b3f862fe297bab41150d736d6a4d54f054266845f78e48190c23"
    sha256 cellar: :any,                 x86_64_linux:  "1e20aa87324ecb0f2ee694164d8665a40e6e82dc6572690934ef04e7a1cbc3ed"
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
