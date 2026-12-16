class Cliamp < Formula
  desc "Retro terminal music player inspired by Winamp"
  homepage "https://www.cliamp.stream"
  url "https://github.com/bjarneo/cliamp/archive/refs/tags/v3.0.2.tar.gz"
  sha256 "0172ae9c88a69f76834c0d90fa6be5049b921ed67f3e9e93c6cef27663f777fd"
  license "MIT"
  head "https://github.com/bjarneo/cliamp.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5395cec76b97cee7523f54c819f55f72138249d648969ff40594af4c3ff68476"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5722e940eb7e3473ec4410ada14b9b7c33dbd81602f636f60b30de7c7d91cc1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f9ac6b9eced8d27d6c2749c140b5d823663015fa01d9e78c9b9b2acd8006be18"
    sha256 cellar: :any,                 arm64_linux:   "7c0f473301c0e665da9364930ca5e79284b4dbc35d34282f3886b69366cbd6ba"
    sha256 cellar: :any,                 x86_64_linux:  "81ab7d45e5be7796325f4052de6a7a3b422ce478f82eaa58bdc9f4443ede2e26"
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
