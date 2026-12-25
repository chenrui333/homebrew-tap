class Pacsea < Formula
  desc "TUI for searching, inspecting, and installing pacman and AUR packages"
  homepage "https://github.com/Firstp1ck/Pacsea"
  url "https://github.com/Firstp1ck/Pacsea/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "00a50866e0b54ad8effb7b0b4591934c0e24aeb2f0eb97328c3a4331a221e7e0"
  license "MIT"
  head "https://github.com/Firstp1ck/Pacsea.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on :linux
  depends_on "oniguruma"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RUSTONIG_SYSTEM_LIBONIG"] = "1"
    # Work around superenv breaking aws-lc-sys `-O0` needed to build CPU Jitter RNG
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"
    inreplace "src/i18n/mod.rs", "/usr/share/pacsea", opt_pkgshare
    system "cargo", "install", *std_cargo_args

    pkgshare.install "config/locales"
    (pkgshare/"config").install Dir["config/*.{conf,yml}"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pacsea --version")

    args = "--config-dir #{testpath}/config"
    output = shell_output("#{bin}/pacsea #{args} --dry-run --install ripgrep")
    assert_match "[DRY RUN] Packages: ripgrep", output
    assert_match "No cache files found to clear", shell_output("#{bin}/pacsea #{args} --clear-cache")
  end
end
