class Fresh < Formula
  desc "Modern terminal-based text editor with plugin support"
  homepage "https://getfresh.dev/"
  url "https://github.com/sinelaw/fresh/archive/refs/tags/v0.5.11.tar.gz"
  sha256 "b4cdf4fa892cff195991c53c80a04ee22f1b705959a9cbcbee6ea21446d7b173"
  license "GPL-2.0-only"
  head "https://github.com/sinelaw/fresh.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ed8654fc0a4ac2f68c2d57aba860f6898097b3a6ab14c3d315de79dbc8729d9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "eb126841502be77e23bd43aaf0089b4f437a714c001be26c601b9bd335c884d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1fc259393fda3ed2045b8cc52be1fa84233f16c32b3ba470a17eb819d61a1668"
    sha256 cellar: :any,                 arm64_linux:   "fdf9e593332457e547e0d7f63bec56f05f2b081e79158321a79262bdf32f9fc1"
    sha256 cellar: :any,                 x86_64_linux:  "92d675e4653e4fd8cb273249e7b6ab94b4b0ef19a97ebf1df21e7557b4cace07"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "oniguruma"

  on_linux do
    depends_on "llvm" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBCLANG_PATH"] = formula_opt_lib("llvm") if OS.linux?

    system "cargo", "install", *std_cargo_args(path: "crates/fresh-editor")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fresh --version")

    env = [
      "XDG_CONFIG_HOME=#{testpath}/.config",
      "XDG_DATA_HOME=#{testpath}/.local/share",
      "XDG_STATE_HOME=#{testpath}/.local/state",
      "XDG_CACHE_HOME=#{testpath}/.cache",
    ].join(" ")

    paths = shell_output("#{env} #{bin}/fresh --no-upgrade-check --cmd config paths")
    assert_match "Fresh directories:", paths
    assert_match testpath.to_s, paths

    sessions = shell_output("#{env} #{bin}/fresh --no-upgrade-check --cmd session list")
    assert_match "No running daemons.", sessions
  end
end
