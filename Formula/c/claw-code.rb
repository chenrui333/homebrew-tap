class ClawCode < Formula
  desc "Claude-compatible coding agent built from the Claw Rust workspace"
  homepage "https://github.com/ultraworkers/claw-code"
  url "https://github.com/ultraworkers/claw-code/archive/refs/tags/v0.1.373.tar.gz"
  sha256 "601f7d650bf3c3cb97048a99d5c86fe01c56becd4f00fea39ea9751c4d238903"
  license "MIT"
  head "https://github.com/ultraworkers/claw-code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2c1f18e350c61541b91e604e58ea5fa66b9ed1127f4940c5c8a1b32de45c76e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7bdb9081165852274828377a1b0a8af15c4e49ac19b2a6337cd800af51fe5881"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8894c3ff85d343e5802b378e97208060975fc1ee223e77ce63ed20062c6cf9dd"
    sha256 cellar: :any,                 arm64_linux:   "7ea5ff719a7516e9f13ba5e2542ed0a169e94ee64d778debc573b2edf5643f8e"
    sha256 cellar: :any,                 x86_64_linux:  "6edbcba58fc87aa270f830373902afe9021225b4a13d81ab1109f694878a5516"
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
