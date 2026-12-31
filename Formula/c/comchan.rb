class Comchan < Formula
  desc "Minimal serial monitor and plotter for embedded applications"
  homepage "https://github.com/Vaishnav-Sabari-Girish/ComChan"
  url "https://github.com/Vaishnav-Sabari-Girish/ComChan/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "ed0a8d8575090596db05f40b214b3b70410d0c6627690f8eac582d189c77bb8b"
  license "MIT"
  head "https://github.com/Vaishnav-Sabari-Girish/ComChan.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e77fe5d0dcb3099ae6982e116ce367a686a88fa3bf69947d9b18fbc56802a34f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "db6cc7666a6ef3bf9d82557ab24e6f6b47bd2658aa9bb1bff1d869e4e6cb914e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a785e6ae096663bd025b87a75b5be83f8f351322c09071c31f04956fa74fee31"
    sha256 cellar: :any,                 arm64_linux:   "9b96df686782d91f66f9e78513666a70c4f74950b156517e7cd5f947555cd521"
    sha256 cellar: :any,                 x86_64_linux:  "d03a3d865000bce8ccce9ff064bbbc3a1fc2d822907278dd9cc391d160d1a089"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "fontconfig"
    depends_on "freetype"
    depends_on "systemd" # for libudev
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/comchan --version")

    shell_output("#{bin}/comchan --generate-config")

    config = if OS.mac?
      testpath/"Library/Application Support/comchan/comchan.toml"
    else
      testpath/".config/comchan/comchan.toml"
    end
    assert_path_exists config
    assert_match 'port = "auto"', config.read
  end
end
