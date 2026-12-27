class RfcReader < Formula
  desc "RFC viewer with TUI"
  homepage "https://github.com/ozan2003/rfc_reader"
  license "MIT"
  revision 2
  head "https://github.com/ozan2003/rfc_reader.git", branch: "master"

  stable do
    url "https://github.com/ozan2003/rfc_reader/archive/refs/tags/v0.11.2.tar.gz"
    sha256 "e58ccf29dc272bcc199c7a9d9418cc6c8aaea78cc7e8680581a5653d17e38350"

    on_linux do
      depends_on "openssl@4"
    end

    # Build the release with Rust bindings that support OpenSSL 4.
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "854a90724aaea879e2a49f832e53cd4824aad06c0e077504655b5440c5bb7317"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "60669340ea10f4a223c18cb7f068fe4838189aab84ebb5947c705eb0f74b95d3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4989f98a832060d18be215cb58b4976cd483c026e1a30f155de59e5e2bb0f342"
    sha256 cellar: :any,                 arm64_linux:   "b96ca8494f17b7c8bfcc3b7b5e424057ed47e05d9221a98a75a133c8e199d227"
    sha256 cellar: :any,                 x86_64_linux:  "82b2f2efe592b0e5ca63d9c7e0f900944b875095926eb6a6fb578ab3f43ebde7"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkg-config" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Build for the CPU that Homebrew selects instead of the build machine.
    inreplace ".cargo/config.toml", 'rustflags = ["-C", "target-cpu=native"]', ""

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rfc_reader --version")
    assert_match "Cache cleared", shell_output("#{bin}/rfc_reader --clear-cache")
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -762,15 +762,14 @@
 
 [[package]]
 name = "openssl"
-version = "0.10.75"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "08838db121398ad17ab8531ce9de97b244589089e290a384c900cb9ff7434328"
+version = "0.10.82"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -794,9 +793,9 @@
 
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
