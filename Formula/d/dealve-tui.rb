class DealveTui < Formula
  desc "Terminal interface for game deal discovery"
  homepage "https://github.com/kurama/dealve-tui"
  url "https://github.com/kurama/dealve-tui/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "b7361e77437307ba967eba74afbdb771712160e5980b5f6d5dfb2deb624f2ad7"
  license any_of: ["MIT", "Apache-2.0"]
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "917519a7fa63532d426624fe4154380fe6abf79187f1617fe5ff0936114db224"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2350e5546000070d6ef25a97bda5bc9c6922820c603aaa98fc3939e2b8a85dfb"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "5caace23e7966575906929118684b34bd5ac6778387ebe6c5453cfd56125eae4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "7eb31523e97a8d89fea0a357a6a597a3f58ec8267d83abb35229a8ebd6226cc8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "63175a7ce7094b8f5d9cd525800008ed0253a0b95e8ca2e304642caa135762ad"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4") if OS.linux?
    system "cargo", "install", "--bin", "dealve", *std_cargo_args(path: "tui")
  end

  test do
    cmd = if OS.mac?
      "printf '\\033' | script -q /dev/null #{bin}/dealve"
    else
      "printf '\\033' | script -q -c '#{bin}/dealve' /dev/null"
    end
    output = shell_output(cmd)
    assert_match "\e[?1049h", output
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1370,15 +1370,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.75"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "08838db121398ad17ab8531ce9de97b244589089e290a384c900cb9ff7434328"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.10.0",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -1402,9 +1401,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.111"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "82cab2d520aa75e3c58898289429321eb788c3106963d0dc886ec7a5f4adc321"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
