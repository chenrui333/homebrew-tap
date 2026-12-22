class Unifly < Formula
  desc "CLI/TUI for UniFi network controller management"
  homepage "https://github.com/hyperb1iss/unifly"
  url "https://github.com/hyperb1iss/unifly/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "012c312d06532d8d19498da3676a7e2b9d2dedbca0a73d3191553f6a87a4a72e"
  license "Apache-2.0"
  head "https://github.com/hyperb1iss/unifly.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "715aa7504ca7c417a8e7f5eb51e612d8f6a83113f9aaed9f498eaebf510c4eb1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5ae1b17c08296b12a4ee153440a944dfd642bbfa22ec2ba272bafddd99ade316"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6a53001935e10f6a0a29e4f5458dd719c29f532315c70ca93bbd0bab0ade8236"
    sha256 cellar: :any,                 arm64_linux:   "4ccd5bf83f6bb2c669adb1a9ecffc241792b6d4cf284c41891bfa9a2298744f3"
    sha256 cellar: :any,                 x86_64_linux:  "ff8611975d923214474d3e6a92ce5f155bff1b205aa1a830fe53132420cadb0c"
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
