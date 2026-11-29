class DeckcraftCli < Formula
  desc "Headless DeckCraft to render, convert and script slide decks, with MCP server"
  homepage "https://getartcraft.com/apps/deckcraft"
  url "https://github.com/storytold/deckcraft/archive/refs/tags/v0.20.0-nightly.20261129.46219243817.1.g39ab63b86bb9.tar.gz"
  version "0.20.0-nightly.20261129.46219243817.1.g39ab63b86bb9"
  sha256 "0934e677e0b795722231c46425da999c734121c7bb1d46d4aa2d9157c69093b1"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/deckcraft.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8248b1a89c61c68a80a548704fc01db435b4e84fa054d75b155129e683394d96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e4cfab62b8d7933f3764f5dfaca5b14f6cae36e76e3552ad49c11b2b0276dd42"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9ee8cf6eeabd56f703ebd79211fffe48f234fb0f93164f2b90ef23cc97bb029f"
    sha256 cellar: :any,                 arm64_linux:   "677bf2d7b9089633c08f1b7020b02d1f71b97ca296e5b40bbf1da95c5340ac1d"
    sha256 cellar: :any,                 x86_64_linux:  "1325b23db9f51ec44cd1559267009d33e07ed41410796b4d5d7a9509913bd4e2"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/deckcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deckcraft-cli --version")

    system bin/"deckcraft-cli", "run", "--cmd", 'slide.new={"layout":"blank"}', "--save", "test.deckcraft"
    info = JSON.parse(shell_output("#{bin}/deckcraft-cli info test.deckcraft"))
    assert_equal 2, info["slides"].length
    assert_equal [0, 1], info["slides"].map { |slide| slide["index"] }

    system bin/"deckcraft-cli", "convert", "test.deckcraft", "test.pptx"
    assert_equal "PK".b, (testpath/"test.pptx").binread(2)

    system bin/"deckcraft-cli", "convert", "test.deckcraft", "test.png"
    assert_equal "\x89PNG".b, (testpath/"test.png").binread(4)
  end
end
