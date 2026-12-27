class OpensnitchTui < Formula
  desc "TUI for OpenSnitch"
  homepage "https://github.com/amalbansode/opensnitch-tui"
  url "https://github.com/amalbansode/opensnitch-tui/archive/refs/tags/v0.0.4.tar.gz"
  sha256 "116725830b11e4acf297ed148ecc3bd7733b2368f3d8a2d25c8ab8d0e664599c"
  license "GPL-3.0-only"
  head "https://github.com/amalbansode/opensnitch-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b6cb1944b974db79f46914446d76a071009ed688a43c78a646f1fcc38c06f123"
    sha256 cellar: :any, arm64_linux:  "f2aaae863a80399933583e38b9287070e938c0399b715b837077fa3bf1967aef"
    sha256 cellar: :any, x86_64_linux: "26aefbbec662cd88654b0d8fbb7858a653aa617e6f65f67fc34f64827e000c3b"
  end

  depends_on "protobuf" => :build
  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # opensnitch-tui is a TUI application
    assert_match version.to_s, shell_output("#{bin}/opensnitch-tui --version")
  end
end
