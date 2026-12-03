class Xytz < Formula
  desc "Beautiful TUI YouTube downloader"
  homepage "https://github.com/xdagiz/xytz"
  url "https://github.com/xdagiz/xytz/archive/refs/tags/v0.9.4.tar.gz"
  sha256 "276da6caa71cdb6ba1229a459968b96fd2730eacacc8f618e865521a30e1110d"
  license "MIT"
  head "https://github.com/xdagiz/xytz.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "190721e6adc61a4d1372e71ac52d061aeb91cee1299ab92160d4c34d1e57f94f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4156c3dded8a7431484712cc0b410d0d2e691ffa7e538484e32e845d2a7131dc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4156c3dded8a7431484712cc0b410d0d2e691ffa7e538484e32e845d2a7131dc"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1303112bd3a14c88cea926820a1e4416b67f215f3aa42ed3cc618cb8683ba0ad"
    sha256 cellar: :any,                 x86_64_linux:  "4318b3251efc13eda7527707740ed3db1441e0d368b021dd347be0b053dc8579"
  end

  depends_on "go" => :build
  depends_on "ffmpeg"
  depends_on "yt-dlp"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/xdagiz/xytz/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xytz --version")
    output = shell_output("#{bin}/xytz --not-a-real-option 2>&1", 1)
    assert_match "not-a-real-option", output
  end
end
