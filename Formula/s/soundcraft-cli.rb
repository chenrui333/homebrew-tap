class SoundcraftCli < Formula
  desc "Headless SoundCraft CLI and MCP server to edit, convert and bounce audio"
  homepage "https://getartcraft.com/apps/soundcraft"
  url "https://github.com/storytold/soundcraft/archive/refs/tags/v0.21.0-nightly.20261130.46360436934.1.gbb486228cd02.tar.gz"
  version "0.21.0-nightly.20261130.46360436934.1.gbb486228cd02"
  sha256 "3581aff753773013d6786fa15a453ccb8a189ba18095b2df57db86a94469bbb5"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/soundcraft.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8bd3c0ea0ffa3ba279c7163888945f239f6d9b921c561570b1a8ac71dbbf7b9f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0a4772ec74c3503ca17a4faa1fc49d463219ffc30a046a81b8e9b6f9bc47d29e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "560b68a150e7d89f3bd6479e956d684ec68e01c4947c43b38120ae126801a924"
    sha256 cellar: :any,                 arm64_linux:   "be92e7a9d863468cd8d4f1a01a089414b6822ffa5c2b0faa0bd0e18ba9db206f"
    sha256 cellar: :any,                 x86_64_linux:  "5495a6974c33fae595cc01954de67d521748b5418fcd127612522d701b99ce79"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/soundcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/soundcraft-cli --version")

    system bin/"soundcraft-cli", "run", "--demo", "--bounce", "demo.wav", "--start", "0", "--end", "0.1"
    info = JSON.parse(shell_output("#{bin}/soundcraft-cli info demo.wav"))
    assert_equal "Wav", info["format"]
    assert_equal 48000, info["sample_rate"]

    system bin/"soundcraft-cli", "convert", "demo.wav", "demo.flac", "--rate", "22050", "--bit-depth", "16"
    info = JSON.parse(shell_output("#{bin}/soundcraft-cli info demo.flac"))
    assert_equal "Flac", info["format"]
    assert_equal "Int16", info["sample_format"]
    assert_equal 22050, info["sample_rate"]
  end
end
