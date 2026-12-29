class LeanCtx < Formula
  desc "Context compression, memory, and routing engine for AI agents"
  homepage "https://leanctx.com"
  url "https://github.com/yvgude/lean-ctx/archive/refs/tags/v3.12.31.tar.gz"
  sha256 "4f7dbd0ca0062bb8a6f776f9791cf95307e4fcc3bdff7ba4fe4dc1784641a8de"
  license "Apache-2.0"
  head "https://github.com/yvgude/lean-ctx.git", branch: "main"

  # Upstream also has tags such as `pre-context-layer-2025-04-17`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c4bf972abc8ce294d2628472f61212f855e2d44747e72f06e8590b8c2da94878"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e55cbc569207ca6ae74b6d8976ab17da762b122691c618f12720fd62df968534"
    sha256 cellar: :any,                 arm64_linux:   "280818336db01e22a470cae2847e98b02f58d520381a88c1e115cc170103fe36"
    sha256 cellar: :any,                 x86_64_linux:  "42abf44982f25fad498f7928dbf4b746643759df3f902d0806dbedbfee2172cb"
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
