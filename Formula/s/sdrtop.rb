class Sdrtop < Formula
  desc "Terminal spectrum monitor for software-defined radios"
  homepage "https://github.com/musithang/sdrtop"
  url "https://github.com/musithang/sdrtop/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "ddb948a80086094931c49d0f4ab7981d3aa324eaf656cb0e9fe63b2ee591ebe4"
  license "GPL-3.0-or-later"
  head "https://github.com/musithang/sdrtop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3e56f46ed052f3394df9ffe31d71da48636335f1b8b5460386aa1bb998288c77"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "384c7bb8107817596b16a2e45d7477115ff40c10565dec4744be84921c13d238"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2182df67df80396d27dd82e576f369d51de4da4a6b800420a2a3dad21987dafa"
    sha256 cellar: :any,                 arm64_linux:   "9ec6386b0c03dfa89afd2ab4d4743135bb43c6b9c141bce336c3c2490718b1cf"
    sha256 cellar: :any,                 x86_64_linux:  "e06317307a94153643250e030d9c4837cf9adef34a0c00099c5158b17bafe1eb"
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
