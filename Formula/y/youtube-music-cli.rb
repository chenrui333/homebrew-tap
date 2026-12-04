class YoutubeMusicCli < Formula
  desc "Terminal user interface music player for YouTube Music"
  homepage "https://involvex.github.io/youtube-music-cli/"
  url "https://github.com/involvex/youtube-music-cli/archive/refs/tags/v0.3.14.tar.gz"
  sha256 "08a40b07fb46276a50e7a901a442631a170dbf9a6c492a0ef8f63cf075d77b44"
  license "MIT"
  head "https://github.com/involvex/youtube-music-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "677b1c8cd03b3da9bcb5b6bb9c28c5f585f7b11415028d96395ba291644c806b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5bff7ca32b86a7dd5bb4155fc66830aaf50fcc925aecaf3dac85ab64b0d0d301"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "874bb47be85a6a77ee236625625a8ba1d4435caf33d1958742110d1d1ce4ae2f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0f290256917727e8901f082cfb957670b0856f126092602cc1e5687d1eb2d304"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6e0eb85052b65c702175aef19048d2bf1036970b3075c1157cc72491542a0c81"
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
