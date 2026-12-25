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
