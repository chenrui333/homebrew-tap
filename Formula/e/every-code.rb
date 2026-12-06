class EveryCode < Formula
  desc "Orchestrate coding agents from OpenAI, Claude, Gemini, and other providers"
  homepage "https://github.com/just-every/code"
  url "https://github.com/just-every/code/archive/refs/tags/v0.6.196.tar.gz"
  sha256 "3e1a7df62c0c48cf18c197958e42452fac6220534e7d20ee13adb8ea1c440253"
  license "Apache-2.0"
  revision 1
  head "https://github.com/just-every/code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "daebb5b46d55af9ceb0eabb1ce2ee4413902ddd24343e8314f545926ebad01e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "966fe89bdbb4aff2ab513d5cb26a3058540952daaf1f028239f760933227cf3d"
    sha256 cellar: :any,                 arm64_linux:   "4631c6f6d06b905659e705decef9641b017478942913ddc93e362a20b8830b7a"
    sha256 cellar: :any,                 x86_64_linux:  "eb7971732b16e6a002884cd220b66922ca74d9d18cfd9e0e920bb03d38ddd95c"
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
    cd "code-rs" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    ENV["CODE_VERSION"] = version.to_s
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "false"
    ENV["CARGO_PROFILE_RELEASE_CODEGEN_UNITS"] = "16"
    cd "code-rs" do
      # Keep upstream's private binary names, but do not shadow VS Code or core's coder.
      inreplace "cli/src/main.rs", 'CLI_COMMAND_NAME: &str = "code"', 'CLI_COMMAND_NAME: &str = "every-code"'
      inreplace "cli/src/main.rs", 'bin_name = "code"', 'bin_name = "every-code"'
      %w[cli tui exec].each do |crate|
        system "cargo", "install", *std_cargo_args(path: crate, root: libexec)
      end
    end
    %w[code code-tui code-exec].each do |exe|
      public_name = exe.sub(/^code/, "every-code")
      (bin/public_name).write_env_script libexec/"bin"/exe, PATH: "#{libexec}/bin:$PATH"
    end
    generate_completions_from_executable(bin/"every-code", "completion", base_name: "every-code")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/every-code --version")
    (testpath/"code-home").mkpath
    ENV["CODE_HOME"] = testpath/"code-home"
    ENV.delete "OPENAI_API_KEY"
    ENV.delete "CODE_API_KEY"
    assert_match "Not logged in", shell_output("#{bin}/every-code login status 2>&1", 1)
  end
end

__END__
--- a/code-rs/Cargo.lock
+++ b/code-rs/Cargo.lock
@@ -4473,15 +4473,14 @@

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
@@ -4514,9 +4513,9 @@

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
