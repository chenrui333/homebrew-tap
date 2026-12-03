class Rustel < Formula
  desc "Terminal live coding studio for the Strudel music pattern language"
  homepage "https://github.com/tzfm/rustel"
  url "https://github.com/tzfm/rustel/archive/refs/tags/v0.1.13.tar.gz"
  sha256 "e906e19deddbc5c66d6344b290f9de5c33eb1fb03f33c0c830d6b22bf1c6002e"
  license "AGPL-3.0-or-later"
  head "https://github.com/tzfm/rustel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6ed12bcff60f68225c8563451f517f4edbae48451badd5f1f0a88907eb9620be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "20c64e50cbfd26ca23a859769fb1cb57446039f4178be5f344fc1a2a791ac7bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "afcc16ae91e0453bf138bbe6f096eefca62b0f78a5aa659e884943797bda0ec8"
    sha256 cellar: :any,                 arm64_linux:   "c4d1e46a0a7defddc1fa546c57fa998b0b35004eb7202332c85fd4bebab252d9"
    sha256 cellar: :any,                 x86_64_linux:  "bb23b7f5ffc2a88cdbc98f64435c1374604ae1b8eb066f985443cef57018ac85"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "dbus"
    depends_on "systemd" # for libudev
  end

  on_intel do
    depends_on "nasm" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"rustel", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rustel --version")

    output = shell_output("#{bin}/rustel query -e 'note(\"c e\")' --end 1/1 --json")
    assert_equal %w[c e], JSON.parse(output).fetch("haps").map { |hap| hap.fetch("value").fetch("note") }
  end
end
