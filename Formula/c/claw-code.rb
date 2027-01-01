class ClawCode < Formula
  desc "Claude-compatible coding agent built from the Claw Rust workspace"
  homepage "https://github.com/ultraworkers/claw-code"
  url "https://github.com/ultraworkers/claw-code/archive/refs/tags/v0.1.391.tar.gz"
  sha256 "5bbccb1c47437bc5df389cd5e712c2678a67be04e56811b777b507d2473fcc32"
  license "MIT"
  head "https://github.com/ultraworkers/claw-code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3c65cf487e4c827a19e55aa66ef0e15b987ca631939472a9be4c28749a6cd5e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2d51ba6ed25e741e6a1ac72a07de7a0b2b31926be50d9ea2d781f72ec6d0d4bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "467ae226f1b923e1bed5375b5affeb5c3203541aa5d5f195fd882a445604f79d"
    sha256 cellar: :any,                 arm64_linux:   "09dea9bef8fdd55d843a742fe8618fd98b40e8128ee7ca5c8024a656a70c5194"
    sha256 cellar: :any,                 x86_64_linux:  "9aaf054f189db526aad9225dee693fa418ece6bb0f186ead7112feefde68ac1a"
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
