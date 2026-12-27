class Spotatui < Formula
  desc "Terminal music player for Spotify and local media"
  homepage "https://github.com/LargeModGames/spotatui"
  url "https://github.com/LargeModGames/spotatui/archive/refs/tags/v0.50.0.tar.gz"
  sha256 "c982c156998106a2df6f578bcc0c241e289855dc6524a1f13f880c43fb466b18"
  license "MIT"
  revision 1
  head "https://github.com/LargeModGames/spotatui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f97fc62e8cc90ce69fa90e929ef2205d6d907fa9c8cfe3a443964f98f72f64c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f0ac5eccac0728b3396b6f03151db99ac881d3dd642bb61d445c20d5d310ea31"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "26c09a809f2d7f9663a27be2e7747d5cda647bc84f650f4c1463f5f609a3c407"
    sha256 cellar: :any,                 arm64_linux:   "bf250022027dfe8da7a1195adbdc9f8593255476710c61d2f2a7ae6147892976"
    sha256 cellar: :any,                 x86_64_linux:  "e966a1af8504a4dbe7df8ac632cdded9c598498edf25cc8736336c315bd06ea7"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "portaudio"

  on_linux do
    depends_on "alsa-lib"
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Homebrew manages upgrades, so do not replace the program with a prebuilt release at startup by default.
    inreplace "src/core/user_config.rs", "disable_auto_update: false,", "disable_auto_update: true,"

    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"spotatui", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/spotatui --version")
    output = shell_output("#{bin}/spotatui history recap --output #{testpath}/recap.html")
    assert_match "Generated recap from 0 qualified listens", output
    assert_path_exists testpath/"recap.html"
  end
end
