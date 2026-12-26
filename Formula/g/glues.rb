class Glues < Formula
  desc "Vim-inspired TUI for taking notes with multiple storage backends"
  homepage "https://github.com/gluesql/glues"
  url "https://github.com/gluesql/glues/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "8afa57262296a213a8a281cbcd3406564edea3005ff8910430caf3abbdc094d6"
  license "Apache-2.0"
  head "https://github.com/gluesql/glues.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9114a2412a3af540f474e2603699f03e92d68611d7dd1a2457c6d81a2521657d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e34b59cb75800a82fa99b29fd0e6be592e8b499d214c69ff8a255f1132a7ea7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "90a34b15c11cb962fae5468c94e98ebc3ca51c52ca933eb31d16515b3fa02bfb"
    sha256 cellar: :any,                 arm64_linux:   "21cbdd7a606d8b6c16f909fbeae51f54c00b6c7cab8ba92d81584a62a1e9cd98"
    sha256 cellar: :any,                 x86_64_linux:  "e5c572cbed862e26f2e6d3e654ae42d5eaec40de65d5ac4b4e377c60d3bf3265"
  end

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
