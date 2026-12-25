class Phetch < Formula
  desc "Gopher client for the terminal"
  homepage "https://github.com/xvxx/phetch"
  url "https://github.com/xvxx/phetch/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "5290b69f0839f703487cfe5faa6351441e4a22bc69ee6f95b8177a9820baa619"
  license "MIT"
  head "https://github.com/xvxx/phetch.git", branch: "master"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@3"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "doc/phetch.1"
  end

  test do
    assert_match "phetch v#{version}", shell_output("#{bin}/phetch --version")

    (testpath/"brew.theme").write <<~EOS
      ui.menu red bold
      item.text green
    EOS
    output = shell_output("#{bin}/phetch --theme brew.theme --print-theme")
    assert_match "ui.menu red bold", output
    assert_match "item.text green", output

    output = shell_output("#{bin}/phetch --tor --tls 2>&1", 1)
    assert_match "can't set both --tor and --tls", output
  end
end
