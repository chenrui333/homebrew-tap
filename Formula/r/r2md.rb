class R2md < Formula
  desc "Entire codebase to single markdown or pdf file"
  homepage "https://github.com/skirdey-inflection/r2md"
  url "https://static.crates.io/crates/r2md/r2md-0.4.4.crate"
  sha256 "a825301857fbc1d40b98910a1b71c08798ebf752ec0dec34b2e726199b448f92"
  license "Apache-2.0"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e1bd1220d02e5a599ef84017ba7a5ffcb9189c7f2efe150191c60b00c20d59f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ecdb7fcb7480da0e9c28989400bc2ce9886a4409088c87c244f562945790a2c4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ea30015864da6dd3ba1e61cd3fc6f0328a02bb42bed1b856319ff361d79e356b"
    sha256 cellar: :any,                 arm64_linux:   "73cb2c8a4ba5847a0661187cc8a0049ad57689e1ba65c9555149f9654b4e9087"
    sha256 cellar: :any,                 x86_64_linux:  "91ec9b56d22af751c6d795be208687f9e73453ea227890b300d542a5d441d51b"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  # Keep the native TLS bindings reproducible with OpenSSL 4.
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/r2md --version")

    (testpath/"test.rs").write <<~RUST
      fn main() {
          println!("Hello, world!");
      }
    RUST

    output = shell_output("#{bin}/r2md #{testpath}")
    assert_match "# r2md Streaming Output", output
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
index 04c4f78..bc3085e 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1402,15 +1402,14 @@ dependencies = [
 
 [[package]]
 name = "openssl"
-version = "0.10.69"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "f5e534d133a060a3c19daec1eb3e98ec6f4685978834f2dbadfe2ec215bab64e"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.8.0",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -1434,9 +1433,9 @@ checksum = "d05e27ee213611ffe7d6348b942e8f942b37114c00cc03cec254295a4a17852e"
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.104"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "45abf306cbf99debc8195b66b7346498d7b10c210de50418b5ccd7ceba08c741"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
