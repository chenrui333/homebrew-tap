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

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d5d1a9c30c5d51eee9695f015f091ba7319ea3d91fdd5f34c7a36f65f766a462"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4edf49bfc54067ac4ae1c4f479364e2e3c93806c727824747b2a31c7889cfbc9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9006e6f567ff02f45450d383c77c11ef61e6057e6aa54a3dda5aaef535f872e6"
    sha256 cellar: :any,                 arm64_linux:   "6824874234ce807677bc2cb463607e07218deb23e440e5bf1a393e0860e95b14"
    sha256 cellar: :any,                 x86_64_linux:  "460224499ae031ce49e3ab63e4951aef06ee69da8455abde6e091cb93ff82b8e"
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
