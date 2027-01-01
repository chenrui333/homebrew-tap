class Fresh < Formula
  desc "Modern terminal-based text editor with plugin support"
  homepage "https://getfresh.dev/"
  url "https://github.com/sinelaw/fresh/archive/refs/tags/v0.5.13.tar.gz"
  sha256 "a14a1d122f0fafe461ec3946b37629fbe318593c6598b4f7d3dba80aafd3b1cc"
  license "GPL-3.0-or-later"
  head "https://github.com/sinelaw/fresh.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "24d90c99104d3b0d46632df4be476093149df6bf66c91d6470be9d1a603ccc03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1aa446be29b1ab183a8e911918d2f3db7a9dfea55fe028cddba2b9cfe463b85f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d5accbfb7c8574e47fd495d526b1d1c89cac5a41c883ee5b45576cfc5985d0ac"
    sha256 cellar: :any,                 arm64_linux:   "fbc27951733c033b10661a82664b097b1a2510d04857aa4883e24b393c3207d7"
    sha256 cellar: :any,                 x86_64_linux:  "2e46ccae82854c87132cc029022d36e16fda6ba2274e318e96c8f834d99064c2"
  end

  # A tap migration to a new name would leave existing installs on the old version.
  deprecate! date: "2026-12-27", because: "is available in homebrew/core as `fresh-editor`",
             replacement_formula: "fresh-editor"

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
