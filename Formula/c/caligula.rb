class Caligula < Formula
  desc "Lightweight TUI for writing disk images"
  homepage "https://github.com/ifd3f/caligula"
  url "https://github.com/ifd3f/caligula/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "f4118f0f4a4c90432ba3b1637dd66b8d7f4abd797d63b527baaa6c2595f1552f"
  license "GPL-3.0-only"
  head "https://github.com/ifd3f/caligula.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0387e9950eed1ec0128989d604f50a8f868cd53f13fb7012148c5df70bb8f023"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ee8691f874517c9df544617a18ca93ed24a36ba6f28067dd144a25f5a5565cc2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ffe4435c115485b04674d315739b082168e5e4ab14eb802b8cea279ed7c29f87"
    sha256 cellar: :any,                 arm64_linux:   "56a57f1cc98f0192af85ad02f6459f28f6c3442ac009fe7ab695e5ab6244b952"
    sha256 cellar: :any,                 x86_64_linux:  "a56a10fb3441a3cffb2efddb3b1db72aadb592cde2338c94917cedcd1d448038"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/caligula --version")

    image = testpath/"disk.img"
    image.write "brew"
    args = "--compression none --hash sha256-#{"0" * 64} --interactive never"
    output = shell_output("#{bin}/caligula burn #{image} #{args} 2>&1", 255)
    assert_match "Hash did not match!", output
    assert_match "Actual: #{image.sha256}", output
  end
end
