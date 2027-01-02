class LeanCtx < Formula
  desc "Context compression, memory, and routing engine for AI agents"
  homepage "https://leanctx.com"
  url "https://github.com/yvgude/lean-ctx/archive/refs/tags/v3.12.33.tar.gz"
  sha256 "4d9b913a282dd34221aaf097e5fb4e62658d1a2e1dbda9b582e0c51d278fda28"
  license "Apache-2.0"
  head "https://github.com/yvgude/lean-ctx.git", branch: "main"

  # Upstream also has tags such as `pre-context-layer-2025-04-17`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "31a5965c8e1a7cd8eb03c9c182243779da781c93e05c32465d7620ca0d120309"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d3261abebee085338708128fafc8eab99737446f3f2b99e79cf2616de629558b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2d0ae0941eb5d30f50d1a5302fd64159227ce3b31d942ddf93d5b995bf9f3598"
    sha256 cellar: :any,                 arm64_linux:   "46c01da08c725b8518378668d684a28a11a03efcb22541767099c8720fa75a0f"
    sha256 cellar: :any,                 x86_64_linux:  "0741dd1c41cdcc5625656f7cb75b1455f57c735c98e03d859cbeb4048cecf7c1"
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
