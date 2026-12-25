class Glues < Formula
  desc "Vim-inspired TUI for taking notes with multiple storage backends"
  homepage "https://github.com/gluesql/glues"
  url "https://github.com/gluesql/glues/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "8afa57262296a213a8a281cbcd3406564edea3005ff8910430caf3abbdc094d6"
  license "Apache-2.0"
  head "https://github.com/gluesql/glues.git", branch: "main"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@3"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "bin/glues")
  end

  service do
    run [opt_bin/"glues", "server", "file", var/"glues"]
    keep_alive true
    log_path var/"log/glues.log"
    error_log_path var/"log/glues.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glues --version")

    # The storage is initialized before the server fails to bind to a documentation address.
    output = shell_output("#{bin}/glues server --listen 192.0.2.1:4000 file notes 2>&1", 1)
    assert_match "os error", output
    refute_match "panicked", output
    assert_match "CREATE TABLE", (testpath/"notes/Note.sql").read
  end
end
