# framework: clap
class Huber < Formula
  desc "Simplify GitHub package management"
  homepage "https://innobead.github.io/huber/"
  url "https://github.com/innobead/huber/archive/refs/tags/v1.0.11.tar.gz"
  sha256 "7648c2840c2747fce2079e19cd57702b573bc03e200400f53125a47f37c4b817"
  license "Apache-2.0"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "df7836b0ce274418015c9895c6c6ed1ba67bf37e0cce91387ea4e9759fc8959d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e0bf5fa2a13261988204ef9aa3ea67d11a2ead35d7a065a3b541e487c37f88ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4f0994e426cd1fc28ed2f3dce5aa95166d1b9d37f0ec01145e4341d3a720464d"
    sha256 cellar: :any,                 arm64_linux:   "fd1d70517eed4d32a1e9d3e1c305a72639b63f0a71089ba3005c9fb6fcd3c41c"
    sha256 cellar: :any,                 x86_64_linux:  "60bb0843ae8c79bc20c1397ccbbe33b9f09cfc99caa0ef32e93be58b78d72399"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build

  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Keep the unsupported macOS standard-library preference out of the command-line parser.
  patch do
    url "https://github.com/innobead/huber/commit/515b36089f4ac1e58862f9c62ebbd74f4fc1825c.patch?full_index=1"
    sha256 "9659c8bd36b4137aa857a090305e26d3ca332e6cf50cb405c105d55c1d64321b"
    type :unofficial
    resolves "https://github.com/innobead/huber/issues/161", "https://github.com/innobead/huber/pull/163"
  end

  # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    ENV["OPENSSL_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args(path: "huber")
  end

  test do
    require "utils/linkage"
    require "yaml"

    ENV.delete "GITHUB_TOKEN"
    system bin/"huber", "--huber-dir", testpath, "--github-base-uri", "https://example.invalid", "config", "save"
    assert_equal "https://example.invalid", YAML.safe_load_file(testpath/"config.yaml").fetch("github_base_uri")

    [
      formula_opt_lib("openssl@4")/shared_library("libcrypto"),
      formula_opt_lib("openssl@4")/shared_library("libssl"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"huber", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1571,15 +1571,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.70"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "61cfb4e166a8bb8c9b55c500bc2308550148ece889be90f609377e58140f42c6"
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
@@ -1612,9 +1611,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.105"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "8b22d5b84be05a8d6947c7cb71f7c849aa0f112acd4bf51c2a7c1c988ac0a9dc"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
