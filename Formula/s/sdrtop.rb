class Sdrtop < Formula
  desc "Terminal spectrum monitor for software-defined radios"
  homepage "https://github.com/musithang/sdrtop"
  url "https://github.com/musithang/sdrtop/archive/refs/tags/v0.8.6.tar.gz"
  sha256 "f36167fb03a6887ec7e8bbf0afb95d86a3201beb0a9e15743d3febcb32cbc087"
  license "GPL-3.0-or-later"
  head "https://github.com/musithang/sdrtop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c76922a3dacccba8ac2a18a9c83d494ec3e7972587e4a5607833f5ce0284d884"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "79053db06f029337255c55c280598262c533e2b4e8a9c2c4fa49e8da7c177592"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b99feaafcebcda4495af64ba6ca01f1d13c8d65031492de5ecd28194fca4cebc"
    sha256 cellar: :any,                 arm64_linux:   "e50f5aeba2e993e46c92537f34435a1c74859d8882dd9ed8e227bf80da3c4f29"
    sha256 cellar: :any,                 x86_64_linux:  "c45cd1d8a73fd877abac5f612c042246bc46b0e7d869cde6e4d7aea9a3d1adf0"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/sdrtop")
    man1.install "target/man/sdrtop.1"
  end

  def caveats
    <<~EOS
      Native SDR backends require the runtime library for your radio.
      Install hackrf, librtlsdr, airspy, airspyhf, or soapysdr as appropriate.
      SoapySDR also needs a driver module. tinySA needs no native SDR library.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sdrtop --version")
    output = shell_output("#{bin}/sdrtop --device invalid 2>&1", 1)
    assert_match "Unknown --device 'invalid'", output
  end
end
