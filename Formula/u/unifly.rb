class Unifly < Formula
  desc "CLI/TUI for UniFi network controller management"
  homepage "https://github.com/hyperb1iss/unifly"
  url "https://github.com/hyperb1iss/unifly/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "2afa09d624e6e82197955e40c586582e9a239f17a926c7989a1752aac4685680"
  license "Apache-2.0"
  head "https://github.com/hyperb1iss/unifly.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e4b89ee0b1e41430c4a49b2ec2ea79794ffc7981bf78342675baaad04fc3cf07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3f50ec8b9aaba84d29bcc240ca98deb0354fae093408ce7fac7fc28701d7bd7f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6ecac2535dda33cadde6296233f80b82da1a18997bbcde12d52e0b8ad954c87f"
    sha256 cellar: :any,                 arm64_linux:   "517f86a2f3163ef0e329238761d11f737a6783f3df0c25f3141aaa134f2e18d0"
    sha256 cellar: :any,                 x86_64_linux:  "e20ab7b3591ddad737ee71ffda824af4e83223afe468b3bf45c07611bd038a38"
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
