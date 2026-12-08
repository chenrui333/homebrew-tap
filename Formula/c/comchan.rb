class Comchan < Formula
  desc "Minimal serial monitor and plotter for embedded applications"
  homepage "https://github.com/Vaishnav-Sabari-Girish/ComChan"
  url "https://github.com/Vaishnav-Sabari-Girish/ComChan/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "b9c42eb8b1e31b5741dd968401e994ce21b58199d1c9b2864b7393235a66bb20"
  license "MIT"
  head "https://github.com/Vaishnav-Sabari-Girish/ComChan.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6735af28d6c31682eeaaf001319d7a853dd2834c9e4683f0c6c8df929ef1ad40"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "90e9127ad97c905d7cf6e3ae730d21249222a84ebe7ced7758555f272721c9d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "58b8fb27cf375678ee6c22e283f69e736e024c74eb8db71bd13ab36adf7a1c11"
    sha256 cellar: :any,                 arm64_linux:   "5f501d85dd91da4875e8c9984fb5b6b75bde73fc399faf6b8bce6e916e5361be"
    sha256 cellar: :any,                 x86_64_linux:  "0850cf47c13be270d8f2e00c96058c77304c0babde80cb7bc1c11b672d0091ea"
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
