class ChessTui < Formula
  desc "Play chess from your terminal"
  homepage "https://github.com/thomas-mauran/chess-tui"
  url "https://github.com/thomas-mauran/chess-tui/archive/refs/tags/2.9.0.tar.gz"
  sha256 "6ffe4c1b7177ed3a546c0b1b82f22f595c16de3989404e49041aacf7624a7584"
  license "GPL-3.0-or-later"
  revision 1
  head "https://github.com/thomas-mauran/chess-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "17569d73140902ae8ea1a4fdda4edc4a18a66b338b69725b1d836e94139c276e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b8e39f221b65a5c8166c4f284de4fc80682b1c48a749dc3e6128371448c66679"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a2ca0d21ce00e5e45187a6bd201dff11c92240b64c251c6a2aa19d0799cb6a80"
    sha256 cellar: :any,                 arm64_linux:   "706abe77470d0ada87ebd0d27772f128973568198a94e6985135d477a857a9ee"
    sha256 cellar: :any,                 x86_64_linux:  "918ca88d44d2eac285a40bd355fe367b4c1737ab19723b733922ad32ffff0fcb"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chess-tui --version")

    output = shell_output("#{bin}/chess-tui --update-skins")
    assert_match "Created skins.json with default content", output

    config_root = if OS.mac?
      testpath/"Library/Application Support"
    else
      testpath/".config"
    end
    assert_path_exists config_root/"chess-tui/skins.json"
  end
end
