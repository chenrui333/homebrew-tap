class YoutubeMusicCli < Formula
  desc "Terminal user interface music player for YouTube Music"
  homepage "https://involvex.github.io/youtube-music-cli/"
  url "https://github.com/involvex/youtube-music-cli/archive/refs/tags/v0.3.18.tar.gz"
  sha256 "129fadb01a991481edb341058d31dc6065731897e79df4b6a7969cb3f1ae1a4c"
  license "MIT"
  head "https://github.com/involvex/youtube-music-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5ec8f38155c053374ea30249aee5cb8549d19f82a047f2674a94e4306288a889"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9e1f5b9500582801daa30afd815890a34e9b98728048067d8983e0ffe9a2f9c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2ceef266f053990c24ab8277330005f0563e31599361ed7b1cbc788c69dc5a91"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2364de5d4c88a5a3027ee225edda8cf88bfb0010ce5314291b1cf7612f23a6bd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "0ca2d7da94ce6e2aee67764ae172b6e07a0e3eac334af32a37157b059fea240d"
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
