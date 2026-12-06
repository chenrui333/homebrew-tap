class Countryfetch < Formula
  desc "Neofetch-like tool for fetching information about your country"
  homepage "https://github.com/nik-rev/countryfetch"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1
  head "https://github.com/nik-rev/countryfetch.git", branch: "main"

  stable do
    url "https://github.com/nik-rev/countryfetch/archive/refs/tags/v0.2.0.tar.gz"
    sha256 "a41f2108ab81af92a4a5550f87409fd0291c710b640fb8edea06392f8b669c4e"

    on_macos do
      depends_on "openssl@4" => :build
    end

    on_linux do
      depends_on "openssl@4"
    end

    # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fea5146281684a5469b1603522e8c8dfa6aae6617304fc2bb2c44b90294216fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0e6cd4af5d1433176d308dc209633a4f97e78e68ad3b993ea8fd2c972a24ba76"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "086e90f5d2278ae2d859db5e672faf7f02035beccac0a9e8900d94084d480feb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "130fce00abf6f369ed4263543dbcd1bf6f074151c9ae68a8cb1279f8585b699d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3019df9e023de4f31d4273bb1c2133479e65fe94403456204e680c13b12aa38a"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    if build.stable?
      inreplace "Cargo.toml", 'openssl = { version = "0.10", features = ["vendored"] }', 'openssl = "0.10"'

      ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
      ENV["OPENSSL_NO_VENDOR"] = "1"
      ENV.prepend_path "PKG_CONFIG_PATH", formula_opt_lib("openssl@4")/"pkgconfig"
    end

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/countryfetch --version")

    output = shell_output("#{bin}/countryfetch --no-color --no-flag --no-palette Japan")
    assert_match "Japan", output
    assert_match "ISO Codes: JP / JPN", output
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1368,15 +1368,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.71"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "5e14130c6a98cd258fdcb0fb6d744152343ff729cbfcb28c656a9d12b999fbcd"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.9.0",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -1409,9 +1408,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.106"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "8bb61ea9811cc39e3c2069f40b8b8e2e70d8569b361f879786cc7ed48b777cdd"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
