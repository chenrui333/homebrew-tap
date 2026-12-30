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
    manifest_sha256 "e2b6db749cd2a7ac7f09fef8309e1c2095080aed3615e817d8f892bc3d26c517"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f594264debf92635c473fb373868302e2a1f22f85840145e0e5c93705a32d9b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0154a9855b61a2a31598c4c75cd67431b35d291536e830cec0289edbe19642ce"
    sha256 cellar: :any,                 arm64_linux:   "ecd7f931fe7b770c406c7929842f97ded993f307e76a59e2afeb444fadb1c534"
    sha256 cellar: :any,                 x86_64_linux:  "9d758bbdf2415cf65607fe84a420e55bbc3fa128b8b2e0f6bea33e082759bd63"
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
