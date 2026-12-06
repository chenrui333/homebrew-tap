class Aim < Formula
  desc "Command-line download/upload tool with resume"
  homepage "https://github.com/mihaigalos/aim"
  url "https://github.com/mihaigalos/aim/archive/refs/tags/1.9.0.tar.gz"
  sha256 "66b24fe3194f9538465b47c9f303e2b787e46490582e16442ef550245dbc75d6"
  license "MIT"
  revision 1
  head "https://github.com/mihaigalos/aim.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b2e4a54f08ac47b32627b0f3b532a2d6f45ad3ef2f0995847efc67ead2a48b95"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "60d497a2d2f3c3046fd126e0bf244d1afcc5e3e4d93d14235ec060c5b33cd77d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "765b3f1c29c2897c07d68ef4ae9b29d035fc4e78eba62e46114e6f46de885893"
    sha256 cellar: :any,                 arm64_linux:   "c37dbc3746c78e8c4da35d664ff5ad40a561a3919a816202e1b0805c2ca4b66f"
    sha256 cellar: :any,                 x86_64_linux:  "efb28f4c995f6ce627f13e1f26deab465659a2fd620926ba0c0cc42b5facfec7"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
  patch :DATA

  # The test verifies folder serving over a loopback HTTP socket.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aim --version")

    output_log = testpath/"output.log"
    pid = spawn bin/"aim", "test", [:out, :err] => output_log.to_s
    sleep 2
    assert_match "Serving on:", output_log.read
  ensure
    Process.kill("TERM", pid)
    Process.wait(pid)
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -19,7 +19,7 @@

 [[package]]
 name = "aim"
-version = "1.8.8"
+version = "1.9.0"
 dependencies = [
  "async-ssh2-lite",
  "async-stream",
@@ -2255,15 +2255,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.76"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "951c002c75e16ea2c65b8c7e4d3d51d5530d8dfa7d060b4776828c88cfb18ecf"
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
@@ -2296,9 +2295,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.112"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "57d55af3b3e226502be1526dfdba67ab0e9c96fc293004e79576b2b9edb0dbdb"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
