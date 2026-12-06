class Tokscale < Formula
  desc "CLI and TUI for AI token usage analytics"
  homepage "https://github.com/junhoyeo/tokscale"
  license "MIT"
  revision 1

  stable do
    url "https://github.com/junhoyeo/tokscale/archive/refs/tags/v4.24.0.tar.gz"
    sha256 "2b9aea554f5a15c314d6db633727d3901f3e8b0c43ac93e4ed453adf97ce79e1"

    on_linux do
      depends_on "openssl@4"
    end

    # Build the release with Rust bindings that support OpenSSL 4.
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e7f902692ace6bac57d63fa615e56582bb5f21b977047fce15f7582286f2fd99"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a146b7d7558f862e7be0e1f1b64a7e2db9335bf89846eeb415db3d172b9c5b71"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "db5f1b346b0724b8690243ce7cac433c2bfbff63385dc92b7b2a022088d2ec11"
    sha256 cellar: :any,                 arm64_linux:   "c7ff0aa92528ee48fc0d44aab769f094cdf6e2f4fe7f4abc5a7f8c65a48812e0"
    sha256 cellar: :any,                 x86_64_linux:  "44fe768ac4cb15dc17338a46c73946bed46fe9adba56064ab441abab3178b566"
  end

  head do
    url "https://github.com/junhoyeo/tokscale.git", branch: "main"

    on_linux do
      # HEAD locks openssl-sys 0.9.111, which rejects OpenSSL 4.
      # TODO: Use OpenSSL 4 when HEAD updates to compatible bindings: https://github.com/rust-openssl/rust-openssl/pull/2591
      depends_on "openssl@3"
    end
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  # Cargo fetches the locked crate graph during the source build.
  allow_network_access! :build

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix(build.head? ? "openssl@3" : "openssl@4") if OS.linux?
    ENV["OPENSSL_NO_VENDOR"] = "1"
    system "cargo", "install", *std_cargo_args(path: "crates/tokscale-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tokscale --version")
    ENV["XDG_DATA_HOME"] = testpath/"share"
    ENV["TOKSCALE_CONFIG_DIR"] = testpath/"config"
    ENV["TOKSCALE_PRICING_CACHE_ONLY"] = "1"
    (testpath/"share/opencode/storage/message/session1/msg.json").write <<~JSON
      {
        "id": "homebrew-message",
        "sessionID": "session1",
        "role": "assistant",
        "modelID": "claude-sonnet-4-20250514",
        "providerID": "anthropic",
        "cost": 0.05,
        "tokens": {"input": 1000, "output": 500, "reasoning": 0, "cache": {"read": 200, "write": 50}},
        "time": {"created": 1718452800000, "completed": 1718452803500}
      }
    JSON
    output = shell_output("#{bin}/tokscale models --json --client opencode --no-spinner")
    report = JSON.parse(output)
    assert_equal 1000, report.fetch("totalInput")
    assert_equal 500, report.fetch("totalOutput")
    assert_equal 1, report.fetch("totalMessages")
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1984,15 +1984,14 @@
 
 [[package]]
 name = "openssl"
-version = "0.10.75"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "08838db121398ad17ab8531ce9de97b244589089e290a384c900cb9ff7434328"
+version = "0.10.82"
+source = "registry+https://github.com/rust-lang/crates.io-index"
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
@@ -2031,9 +2030,9 @@
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.111"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "82cab2d520aa75e3c58898289429321eb788c3106963d0dc886ec7a5f4adc321"
+version = "0.9.118"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
