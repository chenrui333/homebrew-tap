class Vento < Formula
  desc "Lightweight CLI Tool for File Transfer"
  homepage "https://github.com/kyotalab/vento"
  url "https://github.com/kyotalab/vento/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "493ca4d72c756ecc0773cfc2fca1731b03d4a3781107b2e32c2586c5c3600488"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cdb749144595ac1a5360c251f984425ca10fc59b7841cb03cfa1a8ab70fb6cc0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "95b45ea31093b27e280b5c01a0817e7adb582fe15773e932fffb66127a44136a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bb0c2099cb38233624baf4286c4414caf8ba7072ea2d35ec19d064d5a6633aa1"
    sha256 cellar: :any,                 arm64_linux:   "afd7932ac2bfd21f4b8fcb6e802fd5a3bc89fe639703cf4fdbe7d5a6d30b5231"
    sha256 cellar: :any,                 x86_64_linux:  "2019331652a3480c7afd753cb1c5add7e8c610fd1a56624a1edc46c316ccd4b8"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Build the release with Rust bindings that support OpenSSL 4.
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vento --version")

    output = shell_output("#{bin}/vento admin 2>&1", 1)
    assert_match "Error: Failed to load default application configuration", output
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1114,9 +1114,9 @@
 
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
