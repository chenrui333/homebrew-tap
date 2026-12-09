class Fresh < Formula
  desc "Modern terminal-based text editor with plugin support"
  homepage "https://getfresh.dev/"
  url "https://github.com/sinelaw/fresh/archive/refs/tags/v0.5.11.tar.gz"
  sha256 "b4cdf4fa892cff195991c53c80a04ee22f1b705959a9cbcbee6ea21446d7b173"
  license "GPL-2.0-only"
  head "https://github.com/sinelaw/fresh.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3cfaf19bffa4cbebf71af40a6f0fcabb5b5b7647739e0e6e207daab80526e861"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f88138150e00aca3da2be9e20abc9459232254ee365e2447d9fc9a743e791cbf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e311fbe0cfe2f83c93fabde72d6fdbb3c2f6301970044a8d051968fce2f2204c"
    sha256 cellar: :any,                 arm64_linux:   "1ad8c049616be38b7f66bddcee3eda176270d507388c528789a5fbe61d4ee76b"
    sha256 cellar: :any,                 x86_64_linux:  "86eb17a0cda1c83199d9c5f725a1b261bece6ec77e2f781a9fd01c1132dd332e"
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
