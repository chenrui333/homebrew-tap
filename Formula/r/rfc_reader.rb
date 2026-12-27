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
    manifest_sha256 "9f0f284eb875d562d3bda45df2b784f9f332b62ab42be0217946d22b45f57e87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "15b788b44ae80018e3db7ffcb53e5bfef119b68ce18aba9c5babce08725eaaf4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f5cfe94a6e51c3ccc6b45c933041085714a5f6b78233f8f0d0c89849ef2d2bcc"
    sha256 cellar: :any,                 arm64_linux:   "17a7e3ff4819947f8e72e81173cb326e2e67b2966da08188bf9e2c9c70443e4d"
    sha256 cellar: :any,                 x86_64_linux:  "e12e4d8ca690db4cfec6117f91fea96383cc71f91f3d0fc6fe747b9b073c8c98"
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
