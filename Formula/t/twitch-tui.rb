class TwitchTui < Formula
  desc "Twitch chat in the terminal"
  homepage "https://github.com/Xithrius/twitch-tui"
  url "https://github.com/Xithrius/twitch-tui/archive/refs/tags/v3.0.4.tar.gz"
  sha256 "5a03ddfbc8b58fc17d9d124271db48a41a0f9254e4cfab8bd903c1b138adb5f1"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/Xithrius/twitch-tui.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@3"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/twt --version")

    ENV["twt_CONFIG"] = testpath.to_s
    (testpath/"config.toml").write <<~TOML
      [twitch]
      username = "brew"
      channel = "homebrew"
      server = "irc.chat.twitch.tv"
    TOML
    output = shell_output("#{bin}/twt 2>&1", 1)
    assert_match "Websocket server config at 'twitch.server' is not valid", output

    output = shell_output("#{bin}/twt --bypass-invalid-websocket-server 2>&1", 1)
    assert_match "missing one or more of the following: username, channel, token", output
  end
end
