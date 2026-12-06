class Blindfold < Formula
  desc "Generator of .gitignore files using gitignore.io"
  homepage "https://github.com/Eoin-McMahon/Blindfold"
  license "MIT"
  revision 1
  head "https://github.com/Eoin-McMahon/Blindfold.git", branch: "master"

  stable do
    url "https://github.com/Eoin-McMahon/blindfold/archive/refs/tags/v1.2.0.tar.gz"
    sha256 "526ca5d4361a24ea6cb3422515c04519d2b738bab86de52358099ec37a61d59d"

    # Use the tagged package version.
    patch do
      url "https://github.com/Eoin-McMahon/blindfold/commit/cbbe27bc18dd73e37342cb360b3d610c4a7373f9.patch?full_index=1"
      sha256 "a8287cc9764f67ed998caaead601928c6c2a7e66b81277fba0f2639d0e3ed9b0"
      type :backport
      resolves "https://github.com/Eoin-McMahon/blindfold/pull/34"
    end

    # Use the package version for the CLI and lockfile.
    patch do
      url "https://github.com/Eoin-McMahon/blindfold/commit/31e6066997def6a0d7f6822001652f2e0730f1a4.patch?full_index=1"
      sha256 "f51bfab7881ee2471b25f42222d1a655959a38485efc45ee3c8aff70b5492756"
      type :backport
      resolves "https://github.com/Eoin-McMahon/blindfold/pull/35"
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c21b7d4d9e8ec719d369f6aa8f55698f9a7b4f8a1c725e9687d4e0de1bcbcb0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "63a1624aa72090aafde1cfaf8dec781e7230cda55e61eb4a0f7871cae4ac2bdb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "49b24fec270a3d8d4adf8c76309fc62eb817a533ed21c4d7232dd8b7b1bf8d2a"
    sha256 cellar: :any,                 arm64_linux:   "420815f81a3cda87f5f3182f627eb12147d8c8b68f18c391fb08bca2ec54475c"
    sha256 cellar: :any,                 x86_64_linux:  "651aa0c470100e97918c7b16f67f372878070e1815bd089a1be3646c0b9108c6"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/blindfold --version")

    output = shell_output("#{bin}/blindfold list")
    assert_match "Unable to fetch available .gitignore templates", output
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1341,15 +1341,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.73"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "8505734d46c8ab1e19a1dce3aef597ad87dcb4c37e7188231769bd6bd51cebf8"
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
@@ -1373,9 +1372,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.109"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "90096e2e47630d78b7d1c20952dc621f957103f8bc2c8359ec81290d75238571"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
