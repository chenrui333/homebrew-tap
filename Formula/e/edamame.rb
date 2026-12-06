class Edamame < Formula
  desc "Terminal Markdown editor that stays rendered while you edit"
  homepage "https://github.com/mijowi/edamame"
  url "https://github.com/mijowi/edamame/archive/refs/tags/v0.1.9.tar.gz"
  sha256 "d786deef737073452348caf60240e31f877f0dc269201086ed1f070bfcef68e0"
  license all_of: ["Apache-2.0", "OFL-1.1"]
  head "https://github.com/mijowi/edamame.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9b8bf4ca836632367cf154b3db4356a2542f3742baab6b45e7330ebdede80703"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "153ca757e1ddc42c60a45830800aafd1a0719de7d795c0c32519daf1a374c20e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "958df49ecd1b02e9b1428e39ca5d13720c06dd7c8e58b871ca51998f06d883a3"
    sha256 cellar: :any,                 arm64_linux:   "2f6d2d07e1c13b34f12606546351df1d26576125c27dde035b9ea66d2cbf41f9"
    sha256 cellar: :any,                 x86_64_linux:  "615fc85481d44682b25543911a62d0809294fb069e9fa55f97df23a036f4f3db"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    pkgshare.install "src/assets/katex/OFL.txt", "src/assets/katex/FONT_NOTICE.txt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/edamame --version")
    (testpath/"old.md").write("# Homebrew\n\nMarkdown editing.\n")
    cp testpath/"old.md", testpath/"new.md"
    assert_match "has no differences to review", shell_output("#{bin}/edamame --diff old.md new.md 2>&1")
  end
end
