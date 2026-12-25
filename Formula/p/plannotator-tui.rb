class PlannotatorTui < Formula
  desc "Annotate Markdown in the terminal and send feedback to coding agents"
  homepage "https://github.com/plannotator/plannotator-tui"
  url "https://github.com/plannotator/plannotator-tui/archive/refs/tags/v0.24.1.tar.gz"
  sha256 "f0148599432463e49f04aeec5b3b63f2802a895e6fc2c077552149b41c85a0c3"
  license "MIT"
  head "https://github.com/plannotator/plannotator-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b69e9a4523cdbed7588fc04954f0e4f3a1de814c303f63d8dbd7783d614201c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c60b3dc90469babc6b8a18821912513f18e482454d53aa5d9ffc218b3875ce11"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "39d92f19d1be98af6fc0daf2fad8b68cd0c1a4f3c010c9f1b3d0e318b5be9589"
    sha256 cellar: :any,                 arm64_linux:   "d9c6be76085afcb24dbced2229f32f17cf3030c55bdef6a61c1d4fbc056afd54"
    sha256 cellar: :any,                 x86_64_linux:  "dc877202afa0fd2b926de08f4e0303a5f3ef0d7062d1ac3b78b09c8b73a9c1d9"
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
