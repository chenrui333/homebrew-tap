class ClawCode < Formula
  desc "Claude-compatible coding agent built from the Claw Rust workspace"
  homepage "https://github.com/ultraworkers/claw-code"
  url "https://github.com/ultraworkers/claw-code/archive/refs/tags/v0.1.388.tar.gz"
  sha256 "c9b59a26e18bfc31e895b2d67aa62ee7cb116fe6dbf0c027ab0d8f3859f11f7f"
  license "MIT"
  head "https://github.com/ultraworkers/claw-code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a96aeb99225ef53a2992db6b36bd42f590cb6ac4e91410f9826ff074bcc46dc3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e482b5b9ee8dc07e5a82014acdd826281f85fd32b2b9aebd01f753eb94856404"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "213edc33eb131a52e63a4fb368dc0b5a59aa50da9391482b1b2a093319efb4c8"
    sha256 cellar: :any,                 arm64_linux:   "7bce1f67cb0b26a14add75b18dd767591ad85194acfadf7db2e40f115b015b6f"
    sha256 cellar: :any,                 x86_64_linux:  "a5c6fd4077b1790a8f842c84dce9b77d067c4ac314c4d76a19034542c535b678"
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
