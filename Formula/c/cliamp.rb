class Cliamp < Formula
  desc "Retro terminal music player inspired by Winamp"
  homepage "https://www.cliamp.stream"
  url "https://github.com/bjarneo/cliamp/archive/refs/tags/v2.5.0.tar.gz"
  sha256 "80cdbb837892a5f5351c4389264fed6933e68756b5e6e71a395eaa2abb6ad30e"
  license "MIT"
  head "https://github.com/bjarneo/cliamp.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3fefa5270bd59cdf26c91a7726c6b38affc2ca9b48ef9e116d3049db0f2c111d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8780808ff422b1af1d4ab2f55ec783158ec00ab0ceb98bec3875df27f70296b2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f9d193399cd0fd2387f931c66409c574a9b237e9e93c25581e58162f19a374cb"
    sha256 cellar: :any,                 arm64_linux:   "f3508f79c42c3bee01354eb062965fe6183005232ba34ac413866e753f0646dd"
    sha256 cellar: :any,                 x86_64_linux:  "2cd980bfe108df317ef4a5bc38b2dc51ceb9a604a3b8815906c0ad1b2a077428"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "flac"
  depends_on "libogg"
  depends_on "libvorbis"
  depends_on "mpg123"
  depends_on "yt-dlp"

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # cgo is required everywhere: CoreAudio/MediaPlayer bindings on macOS, oto's ALSA driver on Linux.
    ENV["CGO_ENABLED"] = "1"

    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cliamp --version")
    assert_match "No plugins installed.", shell_output("#{bin}/cliamp plugins list")
  end
end
