class YoutubeMusicCli < Formula
  desc "Terminal user interface music player for YouTube Music"
  homepage "https://involvex.github.io/youtube-music-cli/"
  url "https://github.com/involvex/youtube-music-cli/archive/refs/tags/v0.3.21.tar.gz"
  sha256 "87fbfd62e9163078c912dd0079c6cafcecc0e7233c1544d97da9657dd7c83cca"
  license "MIT"
  head "https://github.com/involvex/youtube-music-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2c32ce92745b67676d853b116475b683fa6f0ab3cf5750eb6d6b9ecedcbfe756"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c124a74e68aee55c3701e397c71a2f1f56670e06c4987dadbee3aeea90914d49"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9a39f524e97a832b0953a91c7fe764580240b25765c1befb4c719068d59be4c2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "586ec06702cd4dc56f55f6fd90d89627ed6c990538db4900ef25df4329e8f4e1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ca8b873067a3b0f1505f14dae61a7494338c1f722102ceaa78bebcf123bebe59"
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
