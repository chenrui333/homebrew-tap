class Outside < Formula
  desc "Multi-purpose weather client for your terminal"
  homepage "https://github.com/BaconIsAVeg/outside"
  license "AGPL-3.0-or-later"
  revision 1
  head "https://github.com/BaconIsAVeg/outside.git", branch: "main"

  stable do
    url "https://github.com/BaconIsAVeg/outside/archive/refs/tags/v0.5.0.tar.gz"
    sha256 "012cde0c824c044a15dd3a053b3a84c3d7aeb08f922215e50d70b0e426478de4"

    on_linux do
      # Retain Apple Secure Transport; only the Linux curl backend needs OpenSSL 4 support.
      patch <<~PATCH
        --- a/Cargo.lock
        +++ b/Cargo.lock
        @@ -392,7 +392,7 @@
         [[package]]
         name = "curl-sys"
        -version = "0.4.82+curl-8.14.1"
        -source = "registry+https://github.com/rust-lang/crates.io-index"
        -checksum = "c4d63638b5ec65f1a4ae945287b3fd035be4554bbaf211901159c9a2a74fb5be"
        +version = "0.4.87+curl-8.19.0"
        +source = "registry+https://github.com/rust-lang/crates.io-index"
        +checksum = "61a460380f0ef783703dcbe909107f39c162adeac050d73c850055118b5b6327"
         dependencies = [
          "cc",
      PATCH
    end

    # Build the release with Rust bindings that support OpenSSL 4.
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "eb6ef56e6d8da751d0b0a0252d198ec38209cbe470044606323b1d0f7a11fa49"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "82f4ff7799c06ddddaa6c5704d2c9397af3c31c906b156d459564aaf44247e7a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "379bf04942487ce976b7f34831f2b0e3edff04ecf455df28dbb2e973da4a31b2"
    sha256 cellar: :any,                 arm64_linux:   "85b3573f5a0f1fb2598b09b947619078ec791c97225611e536928ec7a6a371e7"
    sha256 cellar: :any,                 x86_64_linux:  "7f8585a073b2d9d4dd2c52525a4f79cab5d219d40f67d495b294109b2ece0692"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "curl"

  on_macos do
    depends_on "openssl@4" => :build
  end

  on_linux do
    depends_on "openssl@4"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_NO_VENDOR"] = "1"
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/outside --version")

    output = shell_output("#{bin}/outside --stream --output tui 2>&1", 1)
    assert_match "TUI mode cannot be used with streaming mode", output
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1153,15 +1153,14 @@
 
 [[package]]
 name = "openssl"
-version = "0.10.73"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "8505734d46c8ab1e19a1dce3aef597ad87dcb4c37e7188231769bd6bd51cebf8"
+version = "0.10.82"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.9.1",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -1194,9 +1193,9 @@
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.109"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "90096e2e47630d78b7d1c20952dc621f957103f8bc2c8359ec81290d75238571"
+version = "0.9.118"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
