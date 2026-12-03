class HerdrCore < Formula
  desc "Terminal runtime for coding agents"
  homepage "https://herdr.dev/core"
  url "https://github.com/herdrdev/herdr-core/archive/refs/tags/v0.1.23.tar.gz"
  sha256 "1f37912409e40df1214345201cd7cbe74cc6e429ed093864125cbde6d10595cd"
  license all_of: ["Apache-2.0", "MIT"]

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "894240e38ec3802bcd8b3836b0f6591b8fb38a08271888d6a45a4bf37ba19522"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0738124ede4d7589cc44b72d91b559e19b9cb455dc1eda0d2639d856572c25cc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b0674ccfc4091c9dfea23201e5abe4bf5d8d66a274ef2727ed4d2435ae5533cb"
    sha256 cellar: :any,                 arm64_linux:   "5d0c4d580c17d764366f961d7315b60ffc287538c3500356f20c37f898b7a5fd"
    sha256 cellar: :any,                 x86_64_linux:  "89dcaa67d446ef7e0e00c4ea851fe91576b1c2bf928e0af632113acb20f7e876"
  end

  depends_on "rust" => :build
  depends_on "zig@0.16" => :build

  # Tagged GitHub archives omit the Ghostty submodule.
  resource "ghostty" do
    url "https://github.com/ghostty-org/ghostty/archive/1e5cdb865807abc990181efb8ebfa9122955cce2.tar.gz"
    sha256 "3157b5a1ddc11040763a772a154b709ed7939a9626c3d1cd9207ebbab3fd2811"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    resource("ghostty").stage buildpath/"vendor/ghostty"
    ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/"zig-cache"
    # Fetch transitive lazy dependencies used when Cargo builds libghostty-vt offline.
    args = %w[--fetch=all -Demit-lib-vt -Doptimize=ReleaseFast -Dcpu=baseline]
    args << "-Demit-xcframework=false" if OS.mac?
    cd "vendor/ghostty" do
      system "zig", "build", *args
    end
  end

  def install
    ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/"zig-cache"
    system "cargo", "install", *std_cargo_args(path: "crates/herdr-core")
    bin.install_symlink "herdr-core" => "hc"
  end

  test do
    assert_equal (bin/"herdr-core").realpath, (bin/"hc").realpath
    assert_match version.to_s, shell_output("#{bin}/hc --version")
    # The embedded integration guide is usable without starting the Core process.
    skill = shell_output("#{bin}/hc --skill")
    assert_match "hc run", skill
    assert_match "hc wait", skill
    assert_match "hc read", skill
  end
end
