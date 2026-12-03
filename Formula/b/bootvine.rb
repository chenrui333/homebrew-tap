class Bootvine < Formula
  desc "Live tree of systemd boot and shutdown jobs on the console"
  homepage "https://codeberg.org/wvhulle/bootvine"
  url "https://codeberg.org/wvhulle/bootvine/archive/v0.2.0.tar.gz"
  sha256 "d9e2981ec7fb8bf3ef39727604fb148905b57a2403902a7d5a85d1c729ccf9e7"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/wvhulle/bootvine.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4bac861f66848b2b274a51991de94dc1ef021c2484d662ea1922b3d390b47d1e"
    sha256 cellar: :any, arm64_linux:  "c9bcede9200c1ac77c1642df65974b7dd46ac4c9ca9cfb60490f49e8928bbd44"
    sha256 cellar: :any, x86_64_linux: "8960d345958cf8cf7a4606f3857c359034216a270a212bb988f80020eefd2c77"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "dbus"
  depends_on :linux
  depends_on "systemd"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "bootvine")
    pkgshare.install "bootvine/system-files"
    doc.install "docs/install.md", "docs/configuration.md", "docs/guide.md"
  end

  def caveats
    <<~EOS
      The boot console requires systemd >= 246 as PID 1 and a virtual terminal.
      Homebrew does not install or enable boot services or initramfs hooks.
      Upstream unit and hook templates are in:
        #{pkgshare}/system-files
      Review the installation guide before opting into system integration:
        #{doc}/install.md
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bootvine --version")

    config = testpath/"bootvine.toml"
    config.write shell_output("#{bin}/bootvine defaults")
    system bin/"bootvine", "check", config

    config = testpath/"invalid.toml"
    config.write "[timing]\nkeep-final-frame-for = \"soon\"\n"
    output = shell_output("#{bin}/bootvine check #{config} 2>&1", 1)
    assert_match "invalid:", output
  end
end
