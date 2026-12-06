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
    manifest_sha256 "1dd4798cad71da7b57224370446e30764e0ed694e423aa78c1d8cbaef049b599"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bc4e6adaf4634354bac70a0d29c58ebf31e29ef7ccc052a0badfc462dafb7c12"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "717714ca1c97f5ec56810d11945bf8ea56725dc750fe9be57a56062c61bf3003"
    sha256 cellar: :any,                 arm64_linux:   "6ce27c8cf13645bcfb2cbecf8ce4e9de44f6d53421f3a62f43271626e8304803"
    sha256 cellar: :any,                 x86_64_linux:  "fd9957c6d2bfd5ecc732d3e6c4300c9c818ad3e82c15c8029e6201af50213416"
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
