class Gritql < Formula
  desc "Query language for searching, linting, and modifying code"
  homepage "https://docs.grit.io/"
  url "https://github.com/getgrit/gritql.git",
      tag:      "v0.1.0-alpha.1743007075",
      revision: "fe3643396dab7b5cfa62ccd76d23cb0f03cf93e0"
  license "MIT"
  revision 1
  head "https://github.com/getgrit/gritql.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "813f99e6a4a8969e4135948c466b99fae6b73ddfd681185f060c258ccf6a727f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "13d71a08405879b1c42a993c78e83d081466d0f2afa1c1d37b1d51ea5fb3b4d9"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "971dc949ec27962552d1e74faba0818e767531b6d1d04ea178837ef275c2433a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6c2882d668b02b66423205a7bca0c9127db6ff1a972e408179a97177051dea93"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "50782edde61d78b81c49abdbcd2d2529c868c64575ca84a43817eaea13f71f88"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli_bin")
  end

  test do
    system bin/"grit", "--version"
    system bin/"grit", "list"
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -3081,15 +3081,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.64"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "95a0481286a310808298130d22dd1fef0fa571e05a8f44ec801801e84b216b1f"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.4.2",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -3122,9 +3121,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.101"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "dda2b0f344e78efc2facf7d195d098df0dd72151b26ab98da807afc26c198dff"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
