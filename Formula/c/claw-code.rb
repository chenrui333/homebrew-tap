class ClawCode < Formula
  desc "Claude-compatible coding agent built from the Claw Rust workspace"
  homepage "https://github.com/ultraworkers/claw-code"
  url "https://github.com/ultraworkers/claw-code/archive/refs/tags/v0.1.389.tar.gz"
  sha256 "0fd15c5ec5961605ed178b8f31cb841d9e95985fea0d9cb1ed534bc8271eef2f"
  license "MIT"
  head "https://github.com/ultraworkers/claw-code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8f89356e2a2a7d49f7b0ae5811fed950e2db2fd4e3259473cd5765eec6a99fcf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "aab7a850257f9e2e82fea2e7a72af4ebee0b67ed69bc4fbce1856facd68f53f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c03d68b03ff7c26221f399f70e3719ba000b74eaf1e174f89a7aaf2fc8bf26fc"
    sha256 cellar: :any,                 arm64_linux:   "ad3a6fba0b61c9c761a55164f504846b59d44626e26bed9a8db5c45c983dbc9f"
    sha256 cellar: :any,                 x86_64_linux:  "f7c470f923398c14370a75a5d589aa6fe4fea98eb55655f91f36c0430800d89b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    cd "rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    cd "rust" do
      system "cargo", "install", *std_cargo_args(path: "crates/rusty-claude-cli")
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/claw --version")
    (testpath/"project").mkpath
    cd "project" do
      Pathname("session.jsonl").write <<~JSONL
        {"type":"session_meta","version":1,"session_id":"homebrew-session","created_at_ms":1775230717464,"updated_at_ms":1775230717464}
        {"type":"message","message":{"role":"user","blocks":[{"type":"text","text":"homebrew-offline-session-fixture"}]}}
      JSONL
      system bin/"claw", "--resume", "session.jsonl", "/export", "transcript.txt"
      assert_match "homebrew-offline-session-fixture", Pathname("transcript.txt").read
    end
  end
end
