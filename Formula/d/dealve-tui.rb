class DealveTui < Formula
  desc "Terminal interface for game deal discovery"
  homepage "https://github.com/kurama/dealve-tui"
  url "https://github.com/kurama/dealve-tui/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "b7361e77437307ba967eba74afbdb771712160e5980b5f6d5dfb2deb624f2ad7"
  license any_of: ["MIT", "Apache-2.0"]
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "245a7406a130d9f501fae94e84516394816a57fd05087b1b99a67a8a6fa2e41f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "58fb4544b2937e3cf194e2de8151961a8f8a690c0e9d8cfa8156c56c8ee8b4df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "30c2ad1883f607f35250e5d672f0b2247fd4f2c44affd5a4599ed7eb4e4f7eb0"
    sha256 cellar: :any,                 arm64_linux:   "cb0be25a35b7e0a69b823d164b8308ef4504bb641e4a88ba33bd1f7c0ddcf298"
    sha256 cellar: :any,                 x86_64_linux:  "0302e138855daa30735370d2291c7499ae9ca5c90e83985b4c11192ac3005873"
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
