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
    manifest_sha256 "12115dc4fdad90a76a1b58cfe926a7f65e8552881894b76aef04a585702a865b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a6d052c3ba6b97d352b62d8d58f490b570c36ea3bdbb89c32636f911bdebe8df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2192fccbce3c4e1e4e1df03695f4bbc315f5982999921fa760d1d1960fb217d0"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e79386de3af631b7f6b50a648758bfc514b747a686119dc0c5fce69ea2ff0373"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ead8a63b8abba522792cd84f5f0d9a43528633ed2e2e1194652dea703d9fe798"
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
