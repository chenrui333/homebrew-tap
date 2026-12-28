class Gritql < Formula
  desc "Query language for searching, linting, and modifying code"
  homepage "https://docs.grit.io/"
  url "https://github.com/biomejs/gritql.git",
      tag:      "v0.1.0-alpha.1743007075",
      revision: "fe3643396dab7b5cfa62ccd76d23cb0f03cf93e0"
  license "MIT"
  revision 2
  head "https://github.com/biomejs/gritql.git", branch: "main"

  # Homebrew reads `v0.1.0-alpha.1743007075` as `0.1.0-alpha.17`, so every check would report an update.
  # Upstream has not tagged the CLI since March 2025.
  livecheck do
    skip "CLI tags end in a timestamp that cannot be compared"
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0954fed71c6a5f4ce0e840a985d68533a67b46e60eff4f2e11485107ab54276c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "29ecbfd2d91ce922c81f6fb55e6bbc40e8ae36aabb99d023e1dbaac6c6fec78d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bc7434f8212bffb58af64ad1b6b4c8b79304c943306656b1114792c6d91e5345"
    sha256 cellar: :any,                 arm64_linux:   "9e862e643c77f1c55357c6e598664b6f687aa48020475fb989aab01b96c02a5f"
    sha256 cellar: :any,                 x86_64_linux:  "ec6101ee99a8c92486f57edf852b012b016923cbb03b4e362e0e42bf09dcefe0"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
  # Fetch the standard library and updates from the repositories that upstream moved to.
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli_bin")
  end

  test do
    system bin/"grit", "--version"
    system bin/"grit", "list"

    # Send the new address of the standard library to a host that cannot exist.
    ENV["GRIT_GLOBAL_DIR"] = testpath/"grit" # the default is next to `bin`, which tests cannot write to
    ENV["GRIT_TELEMETRY_DISABLED"] = "true"
    (testpath/".gitconfig").append_lines <<~INI
      [url "https://moved.invalid/stdlib"]
        insteadOf = https://github.com/biomejs/gritql-stdlib
    INI
    assert_match "moved.invalid", shell_output("#{bin}/grit init --global 2>&1", 1)
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -3081,15 +3081,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.64"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "95a0481286a310808298130d22dd1fef0fa571e05a8f44ec801801e84b216b1f"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.4.2",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -3122,9 +3121,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.101"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "dda2b0f344e78efc2facf7d195d098df0dd72151b26ab98da807afc26c198dff"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
--- a/crates/gritmodule/src/fetcher.rs
+++ b/crates/gritmodule/src/fetcher.rs
@@ -263,9 +263,14 @@
         }
     };
 
+    // The standard library has moved, but users' configurations still name the old repository.
+    let source = match repo.provider_name.as_str() {
+        "github.com/getgrit/stdlib" => "https://github.com/biomejs/gritql-stdlib.git",
+        _ => &repo.remote,
+    };
     let remote = match &token {
-        Some(token) => inject_token(&repo.remote, token)?,
-        None => repo.remote.to_string(),
+        Some(token) => inject_token(source, token)?,
+        None => source.to_string(),
     };
 
     let mut cloner = RepoBuilder::new();
--- a/crates/cli/src/updater.rs
+++ b/crates/cli/src/updater.rs
@@ -303,7 +303,7 @@
         // necessary if no cargo-dist-style install receipt exists.
         updater.set_release_source(ReleaseSource {
             release_type: ReleaseSourceType::GitHub,
-            owner: "getgrit".to_owned(),
+            owner: "biomejs".to_owned(),
             name: "gritql".to_owned(),
             app_name: app.get_base_name(),
         });
@@ -577,7 +577,7 @@
     }
     updater.set_release_source(ReleaseSource {
         release_type: ReleaseSourceType::GitHub,
-        owner: "getgrit".to_owned(),
+        owner: "biomejs".to_owned(),
         name: "gritql".to_owned(),
         app_name: app.get_base_name(),
     });
