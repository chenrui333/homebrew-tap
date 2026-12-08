class YoutubeMusicCli < Formula
  desc "Terminal user interface music player for YouTube Music"
  homepage "https://involvex.github.io/youtube-music-cli/"
  url "https://github.com/involvex/youtube-music-cli/archive/refs/tags/v0.3.19.tar.gz"
  sha256 "3e4eeeffd0e892fb82df8db1211ba583e62187c2072ce170d6dedaba98b0cf59"
  license "MIT"
  head "https://github.com/involvex/youtube-music-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "02a057713a725e465019e987c4296023bfc27fa10ff4a733754fe98ca8d03b5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "daf5c8bd0c0a83823c0565f6cb49b9b1a5c7bfac6bd4c7364de39e546f7b8fcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f5a20e0f495b5e830c3c2e9efef308efc7a9429a8cc0d25b6cc60efaf8cc992b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8aa66838f0986407a953749c608ad0abf37876ff104b792401dc24369bd7e5e4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "47e09776ad8c66220548df28649c43ef1f60f6c6f3e6199dae9a4227e610a937"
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
