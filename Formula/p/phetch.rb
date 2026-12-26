class Phetch < Formula
  desc "Gopher client for the terminal"
  homepage "https://github.com/xvxx/phetch"
  url "https://github.com/xvxx/phetch/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "5290b69f0839f703487cfe5faa6351441e4a22bc69ee6f95b8177a9820baa619"
  license "MIT"
  head "https://github.com/xvxx/phetch.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a15df38d6f66884aeee4a722844b6b391e1b175cae7c713ea9fba5b7a06e8d13"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ea052077a351e28c88bf44bbfcd5f222ac7116442b67679ef5642a19a5f7e205"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "61bd1d68c74079d99955e03ad4a698af403dd1279b1e5a0576687bf719ffc468"
    sha256 cellar: :any,                 arm64_linux:   "9c5ac49ee804cd1156c816064f297a4517269107de1e37ffc94166b993524dea"
    sha256 cellar: :any,                 x86_64_linux:  "fa68348a6cfdc07ad0320986384835b4737384aebe810bf98880caf3fc4bacb4"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@3"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "doc/phetch.1"
  end

  test do
    assert_match "phetch v#{version}", shell_output("#{bin}/phetch --version")

    (testpath/"brew.theme").write <<~EOS
      ui.menu red bold
      item.text green
    EOS
    output = shell_output("#{bin}/phetch --theme brew.theme --print-theme")
    assert_match "ui.menu red bold", output
    assert_match "item.text green", output

    output = shell_output("#{bin}/phetch --tor --tls 2>&1", 1)
    assert_match "can't set both --tor and --tls", output
  end
end
