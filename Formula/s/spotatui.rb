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
    manifest_sha256 "015b64a3efc003916258979194d4260522b5aa5f8f198d7e0174c6f4a263cde7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "be43c2c29656c9a0587d9d5972f6f7fbf8884bffd17627bd2acced74eff9e535"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c32978fcdea3e6247c37969115d595ae3c038e7085e25d0878d7893c3773200a"
    sha256 cellar: :any,                 arm64_linux:   "5860cd22cef668cfa48936a62ee089f0d55624329a33d8fa57f78121507708f3"
    sha256 cellar: :any,                 x86_64_linux:  "508f514576853dd6c4d93ef2932609d113bd7aea4bd7d18d8424c28f12794aac"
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
