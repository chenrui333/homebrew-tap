class Sdrtop < Formula
  desc "Terminal spectrum monitor for software-defined radios"
  homepage "https://github.com/musithang/sdrtop"
  url "https://github.com/musithang/sdrtop/archive/refs/tags/v0.8.5.tar.gz"
  sha256 "b41bd4c92088f1af823c2a8430b589d4e0ab3b0cb07f3eb53706c928e4408870"
  license "GPL-3.0-or-later"
  head "https://github.com/musithang/sdrtop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3c0a7847ddaaf5c38b2500f7c7182de448d7aa82b1b34aa27f80a9f07d0399b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e94fca9e8e5c865f38935145df6a6618bae1a7e38bc29285bb4a3394a6f37bb2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c0d1963f016373f3c67aafe234da455da5b842478069ba70ecd924049eb16a03"
    sha256 cellar: :any,                 arm64_linux:   "41b77261014f6e87cfab08506d4792ee49c294d2e1d14f50f94e48c1a57ceea8"
    sha256 cellar: :any,                 x86_64_linux:  "7756b2737454ade7fd0c7688a925b986444a02fd01ec81280f094651545f45f4"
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
