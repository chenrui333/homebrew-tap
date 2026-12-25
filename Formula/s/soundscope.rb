class Soundscope < Formula
  desc "TUI app for analyzing audio data such as frequencies and loudness (LUFS)"
  homepage "https://github.com/bananaofhappiness/soundscope"
  url "https://github.com/bananaofhappiness/soundscope/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "d81a36ee9949ff562789b064350cd742cb519ce1cf7093d5f5d40e022b3eec75"
  license "MIT"
  head "https://github.com/bananaofhappiness/soundscope.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3993d802cd1f974f1f50688ec031207b3c310e718d04e43289a678713f508a42"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4e3e196451aa12ef9ba87266895bba5d5dbc68fac4e9fa5781705d871a39e536"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7f4a84236398edd6603ff47f2c2a4bd5466e784275f546934ef1da7a97f68be5"
    sha256 cellar: :any,                 arm64_linux:   "763cae28a2972b119040b1bd6b5455c13e5377fcca9118b95b9fde4d323cdb8b"
    sha256 cellar: :any,                 x86_64_linux:  "220acbfb12c128dee2c9cc702cd41ca4611a605c4b78e8e0b67e276569d92716"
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
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/soundscope --version")

    # FIXME: Upstream requires a working audio input device before it starts the TUI,
    # so a functional runtime test is not deterministic in headless CI.
  end
end
