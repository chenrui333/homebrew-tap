class Sdrtop < Formula
  desc "Terminal spectrum monitor for software-defined radios"
  homepage "https://github.com/musithang/sdrtop"
  url "https://github.com/musithang/sdrtop/archive/refs/tags/v0.8.4.tar.gz"
  sha256 "be2accfa102185372cf1b0aa4776c3c107c1abf788ddaa0eb842ba63767beb4c"
  license "GPL-3.0-or-later"
  head "https://github.com/musithang/sdrtop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4eb60db8060acbff262d7f37cf877a36f90012c5d18ff48cf18296d2f3dc4649"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "56753997d48f4b1fa305751bc3bc68b4dca218b68838ae6b81e789503f897a1a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c694b02ef0d4243e79027db6f4032990838a76b970b5dca9af8cd7dcdd73197a"
    sha256 cellar: :any,                 arm64_linux:   "8f29139e6ec219d409d22fecde86b7918cd2f0535b9f224f5212acdf697bc23a"
    sha256 cellar: :any,                 x86_64_linux:  "966bd362fd5f23fa79ac156ea34b518e318809fc70e149bbab5f586883b9d711"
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
