class Pikpaktui < Formula
  desc "TUI and CLI client for PikPak cloud storage"
  homepage "https://github.com/Bengerthelorf/pikpaktui"
  url "https://github.com/Bengerthelorf/pikpaktui/archive/refs/tags/v0.0.69.tar.gz"
  sha256 "4f4eb0e7c80c080e3022cbe78937e28e86c0f6b49138ee3faeac7d4cbc9ada7a"
  license "Apache-2.0"
  head "https://github.com/Bengerthelorf/pikpaktui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "27b67dd2a092be202d9b2dc73ac3041e2cd7d648849b41525a7701a78b3da2dd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "90d8774b84f538f88528fbaa41a59f330617bd3f5fdeceda1615ca7fd596325c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b1b19f30c06e6c51489a4e90b8dd88b50d5c8271427e33c2dae8d30a7c37999d"
    sha256 cellar: :any,                 arm64_linux:   "b1f407424defdf54cac344dc3e51c2c04c95deb97ca6db92fce8937292a474f6"
    sha256 cellar: :any,                 x86_64_linux:  "c70ba457a29bb4b3ad62672264151dce5acca54997ceac26f8a99aa50f4a2fe5"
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
