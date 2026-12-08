class YoutubeMusicCli < Formula
  desc "Terminal user interface music player for YouTube Music"
  homepage "https://involvex.github.io/youtube-music-cli/"
  url "https://github.com/involvex/youtube-music-cli/archive/refs/tags/v0.3.19.tar.gz"
  sha256 "3e4eeeffd0e892fb82df8db1211ba583e62187c2072ce170d6dedaba98b0cf59"
  license "MIT"
  head "https://github.com/involvex/youtube-music-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b8183970b0e053e7399b7ce85e7eb34519352a5e0cf3e43935cf9c46edda1b29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "736d0a2904c466c18702386fc14c3a0c51f103a46d94744e126103641cebb823"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "34e8ddd56b5345a08715e531657d2de962489857683ccadc05f29d685a8c8df6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0f4126254289efd2c75247fa9cd57965c0dfa3f27c59caa44a24d872a82d9cc0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "4c1d86f41c3f2d533ceb789c91db67374b1f3429455bb971b0bfe314bc409727"
  end

  depends_on "bun"
  depends_on "mpv"
  depends_on "node"
  depends_on "yt-dlp"

  deny_network_access!

  def fetch
    system "npm", "install", "--include=dev", "--legacy-peer-deps",
           *std_npm_args(prefix: false, ignore_scripts: false)
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system formula_opt_bin("homebrew/core/bun")/"bun", "run", "build"
    system "npm", "install", "--offline", *std_npm_args

    notifier_app = "lib/node_modules/@involvex/youtube-music-cli/node_modules/" \
                   "node-notifier/vendor/mac.noindex/terminal-notifier.app"
    rm_r libexec/notifier_app, force: true
    bin.install_symlink libexec/"bin/youtube-music-cli"
    bin.install_symlink libexec/"bin/ymc"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/youtube-music-cli --version")
    assert_match(/plugins?/i, shell_output("#{bin}/youtube-music-cli plugins list 2>&1"))
  end
end
