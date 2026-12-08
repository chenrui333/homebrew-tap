class Sauva < Formula
  desc "Terminal Unicode explorer"
  homepage "https://lusingander.github.io/sauva/"
  url "https://github.com/lusingander/sauva/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "8636a82e8a90e25624f122d67d6b2a34ac29350a066786ebb722dc3aef202a6d"
  license all_of: ["MIT", "Unicode-3.0"]
  head "https://github.com/lusingander/sauva.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "24cdad700f89416c80933b5c2108ad156a1a2be28bca4b2d258840e3fcf02105"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "53c6010bcdabb8b37c8bc16c4b175694acdd5f0f2879be2d902fd013e60f74ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0294eb5636f7a9dfb28d3e1f5729e8c04b4d5ae43bfecf3f954712bae29785e8"
    sha256 cellar: :any,                 arm64_linux:   "7ad14f53811a8d13b447788b7a2140651cae9cf3531caad62ea350cbd6abe86d"
    sha256 cellar: :any,                 x86_64_linux:  "81a8b503e249439b7fb684b925a06b32212cb92edc85f0636d9a45db79b8edf0"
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
