class Sprofile < Formula
  desc "Blazingly fast TUI application for viewing your Spotify listening activity"
  homepage "https://github.com/GoodBoyNeon/sprofile"
  license "MIT"
  revision 1

  stable do
    url "https://github.com/GoodBoyNeon/sprofile/archive/refs/tags/v0.2.0.tar.gz"
    sha256 "453464c1b1a7d25bf4e75ea7222e5cf2aab766469adb0afab8d8f5d999ea50c6"

    on_linux do
      depends_on "openssl@4"
    end

    # Build the release with Rust bindings that support OpenSSL 4.
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "27c5e379d8fda0dc532baa95606a34b04d6d9c3982e86da79e7d3f90f5313726"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "61d38bae7949404ac0c3860f35d78595aea660fb21e6cdcae7e644be2807391a"
    sha256 cellar: :any,                 arm64_linux:   "8cd0cf2d2cd54b78fdc21849cb76532695ec3651516f776538c46aaaa2488824"
    sha256 cellar: :any,                 x86_64_linux:  "4f00335720baf4f9ee97821e3f4860659b3100cde72e5118af96cd882a177610"
  end

  head do
    url "https://github.com/GoodBoyNeon/sprofile.git", branch: "main"

    on_linux do
      # HEAD locks openssl-sys 0.9.102, which rejects OpenSSL 4.
      # TODO: Use OpenSSL 4 when HEAD updates to compatible bindings: https://github.com/rust-openssl/rust-openssl/pull/2591
      depends_on "openssl@3"
    end
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # Fix the stale sprofile version in the v0.2.0 lockfile (Cargo.toml is 0.2.0).
    # TODO: Remove in the next release.
    inreplace "Cargo.lock", "name = \"sprofile\"\nversion = \"0.1.1\"", "name = \"sprofile\"\nversion = \"0.2.0\""
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix(build.head? ? "openssl@3" : "openssl@4") if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    output_log = testpath/"output.log"

    pid = spawn bin/"sprofile", [:out, :err] => output_log.to_s
    sleep 1
    assert_match "* * Welcome to Sprofile! * *", output_log.read
  ensure
    Process.kill("TERM", pid)
    Process.wait(pid)
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -998,15 +998,14 @@
 
 [[package]]
 name = "openssl"
-version = "0.10.64"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "95a0481286a310808298130d22dd1fef0fa571e05a8f44ec801801e84b216b1f"
+version = "0.10.82"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.5.0",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -1030,9 +1029,9 @@
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.102"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "c597637d56fbc83893a35eb0dd04b2b8e7a50c91e64e9493e398b5df4fb45fa2"
+version = "0.9.118"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
