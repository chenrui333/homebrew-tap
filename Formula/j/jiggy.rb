class Jiggy < Formula
  desc "Minimalistic cross-platform mouse jiggler written in Rust"
  homepage "https://0xdeadbeef.info/"
  url "https://github.com/0xdea/jiggy/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "ef6deced3bc492dcf3bdbeb7673312670b7ef5410ec319334417458ece0bcb29"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b0219edfaaaa26443e867d7929b261081f041e6eda8a89e26a7e2e184571e201"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6015bb267ac8c4e61669ea6b2f0324d0bc2dad5892d4b2fa2f070028ebfd969a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "973e332804d78c5070bebe3cc507aa517ca2ce94268b8cd909721783baf933a8"
    sha256 cellar: :any,                 arm64_linux:   "5c3bb2493d49a3b5b08f9b2e6481fc8ddfbd0cd4c0fa842e5b579de1fe90d6eb"
    sha256 cellar: :any,                 x86_64_linux:  "61dbb84887a2b6c4f07da4bb9fa32a98cbfe293b908d59299166dc51540415d2"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "xdotool"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jiggy --version 2>&1", 1)

    # Error: DISPLAY environment variable is empty.
    return if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    begin
      output_log = testpath/"output.log"
      pid = spawn bin/"jiggy", [:out, :err] => output_log.to_s
      sleep 1
      assert_match "Just chillin' for 60s", output_log.read
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
