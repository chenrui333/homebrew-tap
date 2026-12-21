class Cliamp < Formula
  desc "Retro terminal music player inspired by Winamp"
  homepage "https://www.cliamp.stream"
  url "https://github.com/bjarneo/cliamp/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "c2c0cdb192ff1d1d4ccd1593b4444c855e4148e0e783b42b0e9e505b9e67e27f"
  license "MIT"
  head "https://github.com/bjarneo/cliamp.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cbed28e475f786aa9913679404f218fba85298d1a869376cb680d24d78a8122a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8c73a41588e08d19d1ccac2cd68bdd9ef75f29f38db5dea0cf0e9336f22d6a35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3de5349c0a5cb83f8166b5abf72075bec1f89b8f0124f6a9e5f7757fd8adf5d3"
    sha256 cellar: :any,                 arm64_linux:   "2d8bdd36aec59917220ad9f8845c6bede587c8ee14ffca89dba7525c94d0a4ae"
    sha256 cellar: :any,                 x86_64_linux:  "890b0d486d92c7218d6365dd8ebe5ab68039c52331ee44c85c5f8641a86b733f"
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
