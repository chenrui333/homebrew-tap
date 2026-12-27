class Heretek < Formula
  desc "TUI dashboard for GDB"
  homepage "https://github.com/wcampbell0x2a/heretek"
  url "https://github.com/wcampbell0x2a/heretek/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "3ab06a0500e94aa9403cd81abd25f7bc61a7ea19c54f84912816b69067d74d5b"
  license all_of: [
    { any_of: ["MIT", "Apache-2.0"] },
    "AGPL-3.0-only", # evalexpr
  ]
  revision 1
  head "https://github.com/wcampbell0x2a/heretek.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "89658d9e808453e0699fe470bb4174e0f0c8276d93b10bf2ea0e5f809fe7a174"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2a0d3f11d32ab58ab94da571d29be3c30020692476ff037b04ee0d8bf0368b1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6db3374986da0f8fb93ae9932c201cd9e5d454dd7330cf825a4402b352369166"
    sha256 cellar: :any,                 arm64_linux:   "4c1240ca02b622c86a22ca7524dd8076a5e4ce38f7ee5955266dd718cf05ae51"
    sha256 cellar: :any,                 x86_64_linux:  "b14ee23c46b777257aea46ef0445c79e6eeafc32ae829fd6810dd955ec06e95c"
  end

  depends_on "rust" => :build
  depends_on "gdb"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    # evalexpr is linked into the binary, so its license has to come with it.
    crate_version = File.read("Cargo.lock")[/^name = "evalexpr"\nversion = "([^"]+)"/, 1]
    terms = Pathname(ENV.fetch("CARGO_HOME")).glob("registry/src/*/evalexpr-#{crate_version}/LICENSE").first
    odie "evalexpr license not found" if terms.nil?
    (doc/"licenses/evalexpr").mkpath
    cp terms, doc/"licenses/evalexpr"
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/heretek --version")

    output = shell_output("#{bin}/heretek --cmds missing.gdb 2>&1", 1)
    assert_match "Filepath for --cmds does not exist: `missing.gdb`", output

    result = testpath/"result.txt"
    (testpath/"commands.gdb").write "shell echo homebrew > #{result}\n"
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/heretek --cmds commands.gdb") do |r, w, pid|
      Timeout.timeout(60) { sleep 1 until result.exist? && !result.empty? }
    ensure
      Process.kill("KILL", pid)
      # Unread output blocks reaping on macOS until both ends are closed.
      r.close
      w.close
      Process.wait(pid)
    end
    assert_equal "homebrew\n", result.read
  end
end
