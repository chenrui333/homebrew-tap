class Tredis < Formula
  desc "Terminal UI for Redis servers"
  homepage "https://github.com/huseyinbabal/tredis"
  url "https://github.com/huseyinbabal/tredis/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "cabecaa55b0dce4162f88c27a4949102e53563a0cd0945116a6408d6f122b306"
  license "MIT"
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b2c22cccb9dc10c5eba34936451b7def0467bf1a2ca14fdff3bd7e277166827c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b7de13d7e3ccf01d4db5ebe653493b21d43c0f36250f95ae71976b854105a269"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "93c3e48dfaa39f1d72a98805f293ff957f5e39c4efa5c352775b51085e6af4b0"
    sha256 cellar: :any,                 arm64_linux:   "2080b75b39694528f97f72d96a1b34168050cbe19e3f112ecac0569fdaa4d235"
    sha256 cellar: :any,                 x86_64_linux:  "677dd553c34d3a950b63f42ac4f1d054b7994245cd69d09c04579835fac1a352"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  # Build the release with Rust bindings that support OpenSSL 4.
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    if OS.linux?
      openssl = Formula["openssl@4"]
      ENV["OPENSSL_DIR"] = openssl.opt_prefix
      ENV["OPENSSL_LIB_DIR"] = openssl.opt_lib
      ENV["OPENSSL_INCLUDE_DIR"] = openssl.opt_include
      ENV.prepend_path "PKG_CONFIG_PATH", openssl.opt_lib/"pkgconfig"
      ENV["OPENSSL_NO_VENDOR"] = "1"
    end

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tredis --version")

    output = shell_output("#{bin}/tredis --log-level nonsense 2>&1", 2)
    assert_match "invalid value 'nonsense' for '--log-level <LOG_LEVEL>'", output
    assert_match "possible values: off, error, warn, info, debug", output
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1194,15 +1194,14 @@
 
 [[package]]
 name = "openssl"
-version = "0.10.75"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "08838db121398ad17ab8531ce9de97b244589089e290a384c900cb9ff7434328"
+version = "0.10.82"
+source = "registry+https://github.com/rust-lang/crates.io-index"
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
@@ -1235,9 +1234,9 @@
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.111"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "82cab2d520aa75e3c58898289429321eb788c3106963d0dc886ec7a5f4adc321"
+version = "0.9.118"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
