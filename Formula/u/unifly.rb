class Unifly < Formula
  desc "CLI/TUI for UniFi network controller management"
  homepage "https://github.com/hyperb1iss/unifly"
  url "https://github.com/hyperb1iss/unifly/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "853d492ec44093ac6dfa1e15c3047ad1b863ecf8af08789102395537e536485e"
  license "Apache-2.0"
  head "https://github.com/hyperb1iss/unifly.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6230b6d50a74a7fb57056230a4eefcd0c40b3d5c041a2a67d38d0d5abe34514e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "34a3f76eb0fc386c8164be180d10ce0a984afaa4c7b8e8002bec3a16f6126570"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "eae0a4746cc84c4e7704fa0cb63071601ebaaa0520724d8be2ec670ee99144c9"
    sha256 cellar: :any,                 arm64_linux:   "c9b20259572a39c353d3c5bc4f38d72401f6b56b82707bb1d86a9e21c7539e37"
    sha256 cellar: :any,                 x86_64_linux:  "6a6ebc3aba33c0d75cec67a101cc9aee3b46e1d3590f94f44ebfb9f105e91047"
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
