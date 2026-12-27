class ClawCode < Formula
  desc "Claude-compatible coding agent built from the Claw Rust workspace"
  homepage "https://github.com/ultraworkers/claw-code"
  url "https://github.com/ultraworkers/claw-code/archive/refs/tags/v0.1.332.tar.gz"
  sha256 "7465bd98179290eccce3f2594b5e542e2448b6ab1cf552a2c0731ce523fa5cc9"
  license "MIT"
  head "https://github.com/ultraworkers/claw-code.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ceb35646a714caf15e6fa37fc03fcd5e4b02c307e57ef53eb6ec5318c276f115"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9396684fd08aa55e4b1e041c850d60231b6f8f361e679fa236764af937ec85dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "949f5b82fcbfdccd52ed486db2a96ec01917f4ae07d2a09c681f8dbf623f98af"
    sha256 cellar: :any,                 arm64_linux:   "4a3d2c670736d9596bc727b65fe03628e20af87e1b0617a7d0bf3409f89226f4"
    sha256 cellar: :any,                 x86_64_linux:  "9f935f1e80b91c1015c706a8b3cad3bcef8b2f04dacb0bffbce40b641bb3db50"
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
