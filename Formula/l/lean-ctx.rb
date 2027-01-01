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
    manifest_sha256 "95314fd1a7a9c67a66c2597dd4c6b8292cd9c3d0d8331661f0d03eac903d8ee6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "06605caa71756ac2c8d461816dff412cc957ce31cc7d18569b9860446deeeee6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "499b86c36d82455a7b0e367bc20a9eaa15d2f953172908a89dad408c033b1879"
    sha256 cellar: :any,                 arm64_linux:   "406b24ed928400700c25ca80cb184e90ffcb3124f63eed75b7a2411775787141"
    sha256 cellar: :any,                 x86_64_linux:  "eb784b02f3f6ec4f1aec7c2ba919745a3eece59b6b23a72790e1faf9d7fee4af"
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
