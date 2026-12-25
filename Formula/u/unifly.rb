class Unifly < Formula
  desc "CLI/TUI for UniFi network controller management"
  homepage "https://github.com/hyperb1iss/unifly"
  url "https://github.com/hyperb1iss/unifly/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "5ae865a11182f043e86bd5f5167feb6859a4ee0916e657c2219052aa74aebfae"
  license "Apache-2.0"
  head "https://github.com/hyperb1iss/unifly.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fbd1276418f5bc9bad557fbef56ba94fade174d3efed5460db13a0ede7231d00"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6db40982e5a4b91fba60dddc36b60e3f313c503df54b0302534241ea7fbcea78"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d52bf5ada75cb8db0b81fa36f4b7a338cf5aba647d1830b298e0eb29703b9a2c"
    sha256 cellar: :any,                 arm64_linux:   "3cb788fac000cafb3f3b5cf887b673c250aa1f1e563fa9443f95a3cd9faa450a"
    sha256 cellar: :any,                 x86_64_linux:  "2ab9f1d519d0fb5d1cfc03b81313c8eaeb5d98713a7e93730c5dcf1783efd019"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    (buildpath/".cargo/config.toml").delete if OS.linux?
    system "cargo", "install", *std_cargo_args(path: "crates/unifly")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/unifly --version 2>&1")
  end
end
