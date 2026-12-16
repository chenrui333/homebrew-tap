class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "8be80a4f6b5517838fefe56b691fb792ea54f71c65dd899e0d6fe8300ae6a5dd"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c0e9fc1a6c4632fc2130df345d94e09c637557c64f930b59245e1aa00c9a08d3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "46c61dcba9c28c0fdb0befdd173a389a10b4cf8443cbab0b259ae6383c4e5e17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "193f07ecbc9d2cf2bdc2d446fc83945ba293431f243d64307cf11155841bc4a6"
    sha256 cellar: :any,                 arm64_linux:   "c746c0ffc54ee13286e56127002c558d23d4338f4f5df16ea2504224670ee481"
    sha256 cellar: :any,                 x86_64_linux:  "24111ba10c63484902732358db019522ae361ac50bce01957516386244f5a1bf"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["GIT_REF_TYPE"] = "tag"
    ENV["GIT_REF_NAME"] = "v#{version}"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/termtastic --version")

    # Fail before radio discovery by making the application data directory unwritable.
    (testpath/"blocked").write "not a directory"
    output = shell_output("XDG_DATA_HOME=#{testpath}/blocked #{bin}/termtastic 2>&1", 101)
    assert_match "initializing rolling file appender failed", output
  end
end
