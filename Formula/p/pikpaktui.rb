class Pikpaktui < Formula
  desc "TUI and CLI client for PikPak cloud storage"
  homepage "https://github.com/Bengerthelorf/pikpaktui"
  url "https://github.com/Bengerthelorf/pikpaktui/archive/refs/tags/v0.0.71.tar.gz"
  sha256 "1ad139bef49f8aa0005f57de291f9e93ec6ffcf4730fa1990b1dbd828441e366"
  license "Apache-2.0"
  head "https://github.com/Bengerthelorf/pikpaktui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d7cc306dd8b47c4415924c0510d14554dfc1bc51a1c0b0dfbbc166aff4a33004"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0d47cebdfe3b104319db2f4b76f2c19ce421dd303d8de34bbfc570186183403f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fbc6c64721b77a2f44ad00b58e64a463c196d2ca5513876e0c62d8fa690f8adf"
    sha256 cellar: :any,                 arm64_linux:   "74b0355f046c3ff86c36b2bf02937d100fb958a151e19890b59cdb6c7df5858e"
    sha256 cellar: :any,                 x86_64_linux:  "5fced3071d2cb6fd0c99be3f4956bcf0aa2b645a28633e8c905089a2131c38fc"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"pikpaktui", "completions", "zsh", shells: [:zsh])
  end

  test do
    # Disable the background GitHub release check (documented `update_check` setting)
    (testpath/".config/pikpaktui/config.toml").write <<~TOML
      update_check = "off"
    TOML

    assert_match version.to_s, shell_output("#{bin}/pikpaktui --version")

    output = shell_output("#{bin}/pikpaktui ls / 2>&1", 1)
    assert_match "Run `pikpaktui` (TUI) to login first", output
  end
end
