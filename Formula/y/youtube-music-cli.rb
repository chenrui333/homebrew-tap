class YoutubeMusicCli < Formula
  desc "Terminal user interface music player for YouTube Music"
  homepage "https://involvex.github.io/youtube-music-cli/"
  url "https://github.com/involvex/youtube-music-cli/archive/refs/tags/v0.3.21.tar.gz"
  sha256 "87fbfd62e9163078c912dd0079c6cafcecc0e7233c1544d97da9657dd7c83cca"
  license "MIT"
  head "https://github.com/involvex/youtube-music-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f5f4389cb599cd18745df24d386e861e1d2cf946fe2c4d0ed7ab58264d9fd5d6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "89821decf5ce113187b5a9dbecad1cb73f13ffd69c8e3afcaaef601008478ab1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0ec82a777b15d6d79b4cf62ce519df035a5e80dfbec8538161d5a835ee24a49a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9bb103b65e8babc302fb40231456919352d00eb203219fe98f2f978fe54f4652"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "4d2c7ac65d3f8a6bc9bc82dbb254fb0d7684a7acf611ba303766e379103fd130"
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
