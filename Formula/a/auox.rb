class Auox < Formula
  desc "Terminal banking application for SpareBank 1 customers"
  homepage "https://github.com/sverrejb/auox"
  url "https://github.com/sverrejb/auox/archive/a61e3b907ad6883806b06b1e23ee7247e540bee7.tar.gz"
  version "0.0.1"
  sha256 "5fa0c17426ab4554f6d3c4d04aed25e1bc007312790ff107853d84260d6a8028"
  license "MIT"
  revision 1
  head "https://github.com/sverrejb/auox.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1ac409e7d042112280d3c3838f3d30a88e85f77d85df7f8c9e9f69efeb17e839"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0349eca9a6ecf379f953d507e62fe8c8b568dd8ebd86e02e2320df63f39bf359"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "09ac0682b745d8862cf84cf5a2e9473058d11c65191c4f617eb09a4f8ab890cd"
    sha256 cellar: :any,                 arm64_linux:   "88667cb4c0cceff14f37a7076969227fe1b940fddbce0404ae84c2e64d23ddeb"
    sha256 cellar: :any,                 x86_64_linux:  "c5397a1268c2b6290c5bd624f4b19ca6777e943023c586795fa5a5674604f534"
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
    output = shell_output("#{bin}/auox 2>&1", 101)
    config_file = if OS.mac?
      testpath/"Library/Application Support/auox/config.toml"
    else
      testpath/".config/auox/config.toml"
    end

    assert_path_exists config_file
    assert_match "client_id", config_file.read
    assert_match "Config file created at:", output
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1537,15 +1537,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.74"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "24ad14dd45412269e1a30f52ad8f0664f0f4f4a89ee8fe28c3b3527021ebb654"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.10.0",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -1569,9 +1568,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.110"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "0a9f0075ba3c21b09f8e8b2026584b1d18d49388648f2fbbf3c97ea8deced8e2"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
