class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "1b4b6bb51af39d46a5510a54bf4cb8a5a011aed64def12f6b54aa5b7b6d76f2a"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "aa9c8589ad45dac123ca060843166d0a9e9d6701bbe51c51cc6964834b058295"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d552b37048310925e814eb680a2df16cef77a31a01d86da74664197dee653a77"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d78af4ea5a09116904173dac3b70fbca53009abc87ba7759445b240de5626832"
    sha256 cellar: :any,                 arm64_linux:   "a31b784dd622b2bb40d7aeeaf6a8d8bd76e368c7dc88cd39af94852e618892aa"
    sha256 cellar: :any,                 x86_64_linux:  "3ca794cb9ef3f72a5716c4f959053def12970fcd6a4aedcd1c30f8d9930bf9c7"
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
