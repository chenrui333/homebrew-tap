class ClawCode < Formula
  desc "Claude-compatible coding agent built from the Claw Rust workspace"
  homepage "https://github.com/ultraworkers/claw-code"
  url "https://github.com/ultraworkers/claw-code/archive/refs/tags/v0.1.386.tar.gz"
  sha256 "dc2776896c397023fac760460f290dce747b61224401109ee49a30a3f179a199"
  license "MIT"
  head "https://github.com/ultraworkers/claw-code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "989c7e83def3e6c2648fa90e7051517e6d74ef955eb4ff56b1f701f3df3f7ff5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7eb9adbcf87826662cd36bb1bd1092ba078f3ed16771011141c14d1ea76848ca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "641dae9887f7e58bf37a7864fe6b3f785e8a756ae4c436757be343ff02cfe637"
    sha256 cellar: :any,                 arm64_linux:   "06bdf65929ae71d7a58aeb5571d38ba808fd1bf305c0e2a3ccee7be1668345f3"
    sha256 cellar: :any,                 x86_64_linux:  "96104e4dd0a9228659c467c00a696a8e8fa276e25ceb6c047f6d06740706cee6"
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
