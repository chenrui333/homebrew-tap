class Bootvine < Formula
  desc "Live tree of systemd boot and shutdown jobs on the console"
  homepage "https://codeberg.org/wvhulle/bootvine"
  url "https://codeberg.org/wvhulle/bootvine/archive/v0.1.6.tar.gz"
  sha256 "991c5c6fe8a2b312205c66c86a5cd59fa0c7fb445240fc7cd064909b8b6a08cf"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/wvhulle/bootvine.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f60713505a0b6a8f37bd9fcffb0eb7b8a801ce0cbcd1bd3932e70d24e9eb71af"
    sha256 cellar: :any, arm64_linux:  "ace9763e63e230d2299ed809aacdd0d2c087e46a9652ee0f9162c059ce4a12b8"
    sha256 cellar: :any, x86_64_linux: "771d82dda34ec1686a979db1436d19b0db694e5a3eae346fe1d29dc4cde51799"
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
