class R2md < Formula
  desc "Entire codebase to single markdown or pdf file"
  homepage "https://github.com/skirdey-inflection/r2md"
  url "https://static.crates.io/crates/r2md/r2md-0.4.4.crate"
  sha256 "a825301857fbc1d40b98910a1b71c08798ebf752ec0dec34b2e726199b448f92"
  license "Apache-2.0"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2d418b7515f35a0f4b6de6326ef7f1306b5dae4f13516aa6f7947d65a23df074"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d16f601a70a9f680c89fbed8282e3aad690e58bd0cafa06ced7f5e88f0cb759d"
    sha256 cellar: :any,                 arm64_linux:   "d69ee6f31b6c020ed4af651acf242070c3c96d0b37b98fe0cf28a43545de6a9a"
    sha256 cellar: :any,                 x86_64_linux:  "104bbc428f5196d7301352823a530fb0a974b2840d9b27134f052509f764e9fd"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  # Keep the native TLS bindings reproducible with OpenSSL 4.
  patch :DATA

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
