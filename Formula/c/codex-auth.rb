class CodexAuth < Formula
  desc "Switch and manage Codex accounts from the terminal"
  homepage "https://github.com/loongphy/codex-auth"
  url "https://github.com/loongphy/codex-auth/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "d3aee05557b442e72e7d1a6b276d34d7688f155e9e9ebe0c4c80e046cd2755f9"
  license "MIT"
  revision 1
  head "https://github.com/loongphy/codex-auth.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8f1c2213bf20a75dc883d10414c87cf881a4309caaedc19591e06eeb1a7b8168"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6d78c2583ede8ea5b7410a053ca7d41e80d4c1834d89b96cc98145bc7bf073da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a04958db202d68f0292de5b66864917a32613df7220782f9a183888d5969a3aa"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6dd0a6dd8978582809d00833b3cf9a0686e1df4b8a3417ce6aa975234fffe32b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5ff6519d82b521ceb0d6fe2ccfbcc236823b5c979e534217eaf0009a9cba8605"
  end

  depends_on "zig" => :build
  depends_on "curl"
  depends_on "node"

  deny_network_access!

  def install
    system "zig", "build", *std_zig_args(prefix: libexec, release_mode: :safe)
    (bin/"codex-auth").write_env_script libexec/"bin/codex-auth",
      CODEX_AUTH_NODE_EXECUTABLE: formula_opt_bin("node")/"node",
      PATH:                       "#{formula_opt_bin("curl")}:$PATH"

    generate_completions_from_executable(bin/"codex-auth", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/codex-auth --version")
    ENV["CODEX_HOME"] = testpath/"codex"
    (testpath/"codex").mkpath
    account_id = "67000000-0000-4000-8000-000000000001"
    payload = {
      email:                         "brew@example.com",
      "https://api.openai.com/auth": {
        chatgpt_account_id: account_id,
        chatgpt_user_id:    "user-homebrew-fixture",
        chatgpt_plan_type:  "plus",
      },
    }
    encoded = [JSON.generate(payload)].pack("m0").tr("+/", "-_").delete("=")
    # Unsigned, nonsecret fixture: no API refresh or real authentication is performed.
    (testpath/"codex/auth.json").write JSON.generate(
      tokens: { id_token: "eyJhbGciOiJub25lIn0.#{encoded}.sig", account_id: },
    )
    result = JSON.parse(shell_output("#{bin}/codex-auth list --skip-api --json"))
    account = result.fetch("accounts").fetch(0)
    assert_equal "brew@example.com", account.fetch("email")
    assert_equal "user-homebrew-fixture::#{account_id}", account.fetch("account_key")
    assert_equal account.fetch("account_key"), result.fetch("active_account_key")
  end
end
