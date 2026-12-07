class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "1b4b6bb51af39d46a5510a54bf4cb8a5a011aed64def12f6b54aa5b7b6d76f2a"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "968d12c08c9755301cbd8f6f98d0e7bb5387db07e7c0b24c589bdf8e108a7cb4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7da18ab05816d30f5fe6ba239ace0bdf6d904012467f43d22b1ab9de641876f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "46619ce86c635a352c623af52b484a65cbba8796e13c35b93976a5c1f4a48294"
    sha256 cellar: :any,                 arm64_linux:   "72fb9975eeed37336d48b1206b00f9bbecb2fa21d2685882d0eb1e252384d852"
    sha256 cellar: :any,                 x86_64_linux:  "18c20f1d195f718bed10e9754e9bea172d1afd784f076de21c7213d7a0c5cd19"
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
