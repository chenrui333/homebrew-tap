class Mitos < Formula
  desc "Fast and minimal modal text editor"
  homepage "https://github.com/mitos-editor/mitos"
  url "https://github.com/mitos-editor/mitos/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "e203cf8b37fef3a2ddb4fb3154dfabb111d5ae63d1c4679eec6a056e0b1e7839"
  license "MPL-2.0"
  revision 1
  head "https://github.com/mitos-editor/mitos.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "23606fb9de0d31710db0ebb33146e0fa0cd63e52336a8cbd696512046e6fb9a3"
    sha256 cellar: :any, arm64_tahoe:   "12cb8bb83a87ff5a725b0c6510805e088809f24e70c4a7112ea24996592d30cf"
    sha256 cellar: :any, arm64_sequoia: "2f8d442ea5210384c39521741d7ab653917a97c3a51ff7fcf5f0b19ad9f0d230"
    sha256 cellar: :any, arm64_linux:   "484f1149d01ccd1e90a27f681a70e44c9e35a9b0658765653c9a94a9629782c1"
    sha256 cellar: :any, x86_64_linux:  "5c70bb907a8ba1cd8068b9a0567c2adedd62d5de6d520536ebb0fb4cfbcdaa93"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    # Use upstream's CLI to fetch commit-pinned grammars before the offline install.
    ENV["MITOS_DISABLE_AUTO_GRAMMAR_BUILD"] = "1"
    ENV["MITOS_DEFAULT_RUNTIME"] = pkgshare/"runtime"
    system "cargo", "run", "--release", "--locked", "--offline",
           "--package", "term", "--bin", "ms", "--", "--grammar", "fetch", "--strict"
  end

  def install
    ENV["MITOS_DISABLE_AUTO_GRAMMAR_BUILD"] = "1"
    ENV["MITOS_DEFAULT_RUNTIME"] = pkgshare/"runtime"
    system "cargo", "install", *std_cargo_args(path: "crates/term")
    with_env("CARGO_MANIFEST_DIR" => buildpath.to_s) do
      system bin/"ms", "--grammar", "build", "--strict"
    end
    rm_r "runtime/grammars/sources"
    pkgshare.install "runtime"
    bash_completion.install "contrib/completion/ms.bash" => "ms"
    fish_completion.install "contrib/completion/ms.fish"
    zsh_completion.install "contrib/completion/ms.zsh" => "_ms"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ms --version")
    output = shell_output("#{bin}/ms --health rust")
    assert_match(/Tree-sitter parser:.*✓/, output)
    assert_match(/Highlight queries:.*✓/, output)
  end
end
