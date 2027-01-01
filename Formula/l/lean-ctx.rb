class LeanCtx < Formula
  desc "Context compression, memory, and routing engine for AI agents"
  homepage "https://leanctx.com"
  url "https://github.com/yvgude/lean-ctx/archive/refs/tags/v3.12.32.tar.gz"
  sha256 "4c0fe4ff374ccb385ec89eaffb42f0760509b857e524f83c4f1cecdc31f387f8"
  license "Apache-2.0"
  head "https://github.com/yvgude/lean-ctx.git", branch: "main"

  # Upstream also has tags such as `pre-context-layer-2025-04-17`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "71a8eb77993527a77ba8f4fbb1fa0e3ae93047ece42ebcecdfec9b000564bcd2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6c424f287b543f295be82f6c8be372741735fc82060259f13fcdf1602491d769"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "99b6888e9418a62bf9daf52c30b1962a64c77945161d7b82cbfa99a6db47c92a"
    sha256 cellar: :any,                 arm64_linux:   "ed2b19ab802b69cdd92ba1109d6bec8a7a1b44ab78c4ba6f3f7f742f30002418"
    sha256 cellar: :any,                 x86_64_linux:  "017ce9adfd3fe55dfe42b07bb8a29424e4e6b1721cc2ca6811920da1ee7a6eea"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime"

  deny_network_access!

  def fetch
    cd "rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    # Avoid an expensive single-threaded fat-LTO link on ARM builders.
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "off"
    ENV["CARGO_PROFILE_RELEASE_CODEGEN_UNITS"] = "16"
    system "cargo", "install", *std_cargo_args(path: "rust/crates/lean-ctx")
    prefix.install "THIRD_PARTY_NOTICES"
    generate_completions_from_executable(bin/"lean-ctx", "completions")
  end

  service do
    run [opt_bin/"lean-ctx", "serve", "--_foreground-daemon"]
    keep_alive true
    log_path var/"log/lean-ctx.log"
    error_log_path var/"log/lean-ctx.log"
  end

  test do
    require "json"

    assert_match version.to_s, shell_output("#{bin}/lean-ctx --version")
    ENV["XDG_CACHE_HOME"] = testpath/"cache"
    runtime = shell_output("#{bin}/lean-ctx embeddings status")
    assert_match "version #{Formula["onnxruntime"].version}", runtime
    refute_path_exists testpath/"cache/lean-ctx/models"

    (testpath/"example.rs").write <<~RUST
      // A fixture comment that compression should remove.
      pub fn greeting(name: &str) -> String {
          // Build a friendly message for the caller.
          let message = format!("Hello, {}!", name);
          message
      }
    RUST
    result = JSON.parse(shell_output("#{bin}/lean-ctx compress diff example.rs --json"))
    diff = result.fetch("diff")
    assert_match(%r{^-\d+: // A fixture comment that compression should remove\.$}, diff)
    assert_match(%r{^-\d+: +// Build a friendly message for the caller\.$}, diff)
    added_lines = diff.lines.grep(/^\+\d+:/).join
    assert_match 'let message = format!("Hello, {}!", name);', added_lines
    assert_match(/^\+\d+: +message$/, added_lines)
    refute_match "//", added_lines
    refute_match(/^-\d+:.*pub fn greeting/, diff)
  end
end
