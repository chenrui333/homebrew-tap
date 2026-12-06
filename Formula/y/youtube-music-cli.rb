class YoutubeMusicCli < Formula
  desc "Terminal user interface music player for YouTube Music"
  homepage "https://involvex.github.io/youtube-music-cli/"
  url "https://github.com/involvex/youtube-music-cli/archive/refs/tags/v0.3.16.tar.gz"
  sha256 "a60aa8271976beb0e9fc89ea91781ec77a7893a08cb1cde6ffcfc7591dafeb74"
  license "MIT"
  head "https://github.com/involvex/youtube-music-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dea2498565268280520e04c25df7cccdc44eb0984e450b5542fdea61d0db4118"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f2e5e612404bb08dc8d5f0095f561c8f3132e85f540c864ad150545b95990753"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8a7798b152c9d07ebd1c5bd1c8dac13551e58cbc7aa75ecca14234a557e71122"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b70b01c2bd1478848550e7d0ccfb18f35f1d2b61c55b62c53a49e2381fa3349e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "0960bc8e8ade6bad0ad628be7db679a1de91702e3e813e9d506d4bedbba1774a"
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
