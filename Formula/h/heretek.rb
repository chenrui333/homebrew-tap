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
    manifest_sha256 "25837238036eb7cdd1db92d5a7eb9a6d96415756c5d4d9af0aed73b7361d89f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d826de767a092c7b61092427ff9c4c27ab2194f74cd0b271f014b85f8258bab1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2f0b6cfd221d30f2876682f2b55e800c0f458ec0ea3a6588cf317c16277f44ac"
    sha256 cellar: :any,                 arm64_linux:   "6bf237adc16961a5881873f82630c3981ee4cff580acd04f14b39284e985c612"
    sha256 cellar: :any,                 x86_64_linux:  "6a7d0cc9c29792774430346375f09e5f0049da5ef4249d98350ecf349f41183e"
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
