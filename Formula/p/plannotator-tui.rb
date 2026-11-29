class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "1c384d49258512090a8866e34a95401796cbfd2478f653ba291c2045f3c53a69"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "83cd7124227144c197c34e2d8114b6f05b809fd8aa3a5d92b648d41236c043eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a2041f08b2b61e25f187496155870708b8f292920a4fe5f21262dd2d2bf25958"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f0f4f865c6682b370a3c9fb6eea591ad53a5c4977286d21657048368e859d42d"
    sha256 cellar: :any,                 arm64_linux:   "cd72cf7a91d10a2eb24a92bf8a357c0e89dd439ab3c27aa73a656ec9a651c613"
    sha256 cellar: :any,                 x86_64_linux:  "4c6af97cd9809042fcf61cbfcd3a8d2109252a98ce689f782d7c4a9682b38adf"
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
