class Bootvine < Formula
  desc "Live tree of systemd boot and shutdown jobs on the console"
  homepage "https://codeberg.org/wvhulle/bootvine"
  url "https://codeberg.org/wvhulle/bootvine/archive/v0.6.0.tar.gz"
  sha256 "605e9d40d0e94c6ab9873623eae5e1db8bf9ac3e5a9f1aff48ffc3f98d97eba0"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/wvhulle/bootvine.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "28c5133ef57241396ef1442251f6713d6fd8fd8f9d451e920da5f7cccf93c5a5"
    sha256 cellar: :any, arm64_linux:  "925098aafb0d4a38c03723ed06d0d7181c9df1656823a911e3e71ed08201ab75"
    sha256 cellar: :any, x86_64_linux: "9d7cd1d62f9dec871e92f81f2376473bc0ccd3a7482eaee23806d2cffce173f7"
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
    pkgshare.install "bootvine-systemd/system-files"
    doc.install "docs/install.md", "docs/install", "docs/configuration.md", "docs/guide.md", "docs/kmscon.md"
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
