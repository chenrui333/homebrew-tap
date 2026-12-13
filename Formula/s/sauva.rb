class Sauva < Formula
  desc "Terminal Unicode explorer"
  homepage "https://lusingander.github.io/sauva/"
  url "https://github.com/lusingander/sauva/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "dfbd17cbdbd53f2f02a22b837b2c4b9c9461b411447d29c57bdcc6520a1ab1b0"
  license all_of: ["MIT", "Unicode-3.0"]
  head "https://github.com/lusingander/sauva.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8898fe5bd91a7a3064a04bee1b28f4d564bd0397c861a819b999fa82f08adbf0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9519e789552592008a90bd4ac0c378e0e5a23391167db5f779ff30e54f15be7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c8b3f300ee05581832adf30796bf00bf5a00c15b4789ef03adee30f6d7dc255e"
    sha256 cellar: :any,                 arm64_linux:   "54e281bb2a200e907943788b58302e2fd802fe54de375e950ea9b5dfeb796210"
    sha256 cellar: :any,                 x86_64_linux:  "a679b644e361328572115627a9eb6d27a6b6da2009705f93a6dddc0ca3ff1143"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "fontconfig"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Fontconfig is loaded by soname rather than linked on Linux.
    ENV.append "RUSTFLAGS", "-C link-arg=-Wl,-rpath,#{formula_opt_lib("fontconfig")}" if OS.linux?
    system "cargo", "install", *std_cargo_args
    doc.install "LICENSE", "UNICODE-LICENSE.txt", "THIRD_PARTY_NOTICES.md"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sauva --version")

    report = JSON.parse(shell_output("#{bin}/sauva -o json --text 'Á😀'"))
    assert_equal 3, report.dig("metrics", "code_points")
    assert_equal 2, report.dig("metrics", "graphemes")
    assert_equal "Á😀", report.dig("normalization", "nfc", "text")
    assert_equal "COMBINING ACUTE ACCENT", report.dig("code_points", 1, "properties", "name")
    assert_equal 230, report.dig("code_points", 1, "properties", "canonical_combining_class")
    assert_equal [0, 2], report.dig("graphemes", 0, "code_point_range")

    output = shell_output("#{bin}/sauva -o plain U+00BD")
    assert_match "VULGAR FRACTION ONE HALF", output
    assert_match "Numeric Value: 1/2", output

    output = shell_output("#{bin}/sauva -o json U+110000 2>&1", 2)
    assert_match "between U+0000 and U+10FFFF", output
  end
end
