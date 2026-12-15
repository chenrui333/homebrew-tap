class Cliamp < Formula
  desc "Retro terminal music player inspired by Winamp"
  homepage "https://www.cliamp.stream"
  url "https://github.com/bjarneo/cliamp/archive/refs/tags/v3.0.1.tar.gz"
  sha256 "216f55d2365a5882753f2183548daf1de7b14cadb2f473e84664e7003e4591ca"
  license "MIT"
  head "https://github.com/bjarneo/cliamp.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c5dbaec3817db9c42eb161eacda8e8f6e72c3f61341323d6156349845b1d2647"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "29b043b7bc151c1211611ea210fbef02818babd2b58eb9ba7164af306fed6bb1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "24c7940819cc317547a68efb466a92cd6365b9943fa53bc75d25f2025a8c2431"
    sha256 cellar: :any,                 arm64_linux:   "99d0862282c95375ebeab86c0d774f08b39057d25a0d99f26207071f5984620c"
    sha256 cellar: :any,                 x86_64_linux:  "cadc6c5cc4039cd380958ea3756cedc9555102ee415a6658859aa46bc304951b"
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
