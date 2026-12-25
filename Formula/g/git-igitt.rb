class GitIgitt < Formula
  desc "Interactive Git terminal application with structured Git graphs"
  homepage "https://github.com/git-bahn/git-igitt"
  url "https://github.com/git-bahn/git-igitt/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "677c3d257ed70e3df672a56714c645a432388a047496fd9ccc1389a11cea008d"
  license "MIT"
  head "https://github.com/git-bahn/git-igitt.git", branch: "master"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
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
    assert_match version.to_s, shell_output("#{bin}/git-igitt --version")

    system "git", "init", "--quiet"
    assert_equal "No branching model set", shell_output("#{bin}/git-igitt model")
    system bin/"git-igitt", "model", "simple"
    assert_equal "simple", shell_output("#{bin}/git-igitt model")

    output = shell_output("#{bin}/git-igitt model missing 2>&1", 1)
    assert_match "No branching model named 'missing'", output
    refute_match "panicked", output
  end
end
