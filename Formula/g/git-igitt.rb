class GitIgitt < Formula
  desc "Interactive Git terminal application with structured Git graphs"
  homepage "https://github.com/git-bahn/git-igitt"
  url "https://github.com/git-bahn/git-igitt/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "677c3d257ed70e3df672a56714c645a432388a047496fd9ccc1389a11cea008d"
  license "MIT"
  revision 1
  head "https://github.com/git-bahn/git-igitt.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bef733179ab7fb4d62ef3480847944911924dd95be5ad2c9f3a4a5e1196b02d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "db60d1df196895436c4ffb707c3473d7663dc70d79782490890bdaf451e1810a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5bcab3c28db75118d9f525c7cbc1298f3a14efa1f82ddd69293cf1a5f467cdeb"
    sha256 cellar: :any,                 arm64_linux:   "e870ad6850d4267b96a6575576c7fffe4012bd811b77a12bb81c98766d6daf2c"
    sha256 cellar: :any,                 x86_64_linux:  "30432df46a19113dfe5a266daccfd8aa5ca2441660bc01f31d88799e530730f5"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # libgit2-sys 0.18 needs libgit2 1.9
  depends_on "oniguruma"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["RUSTONIG_DYNAMIC_LIBONIG"] = "1"
    ENV["RUSTONIG_SYSTEM_LIBONIG"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "utils/linkage"

    assert_match version.to_s, shell_output("#{bin}/git-igitt --version")

    system "git", "init", "--quiet"
    assert_equal "No branching model set", shell_output("#{bin}/git-igitt model")
    system bin/"git-igitt", "model", "simple"
    assert_equal "simple", shell_output("#{bin}/git-igitt model")

    output = shell_output("#{bin}/git-igitt model missing 2>&1", 1)
    assert_match "No branching model named 'missing'", output
    refute_match "panicked", output

    library = formula_opt_lib("libgit2@1.9")/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"git-igitt", library),
           "No linkage with libgit2! Cargo is likely using a vendored version."
  end
end
