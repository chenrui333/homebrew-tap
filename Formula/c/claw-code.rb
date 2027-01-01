class ClawCode < Formula
  desc "Claude-compatible coding agent built from the Claw Rust workspace"
  homepage "https://github.com/ultraworkers/claw-code"
  url "https://github.com/ultraworkers/claw-code/archive/refs/tags/v0.1.391.tar.gz"
  sha256 "5bbccb1c47437bc5df389cd5e712c2678a67be04e56811b777b507d2473fcc32"
  license "MIT"
  head "https://github.com/ultraworkers/claw-code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6be2504b365339c269f8713ec9750db7e7f7981b9d6e3064ce0991a5b665c16b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "710f7cd1c2fe818a97ab4aa46479525d398d5e0767c879274924504884d14d00"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a249802e3875e5a9af632cd982b013bdd007608af7baf3ad860d6b569e25c99d"
    sha256 cellar: :any,                 arm64_linux:   "f31b38eff5abe129df9bc3fa2d2fa69eee693dcd4cf152e80a14143e2472cde2"
    sha256 cellar: :any,                 x86_64_linux:  "4c5b460809c8ced1fc5b496d5e18f48e0399225309eb82aed768115d750d0080"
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
