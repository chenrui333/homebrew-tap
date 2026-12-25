class Bmm < Formula
  desc "Command-line and TUI bookmarks manager"
  homepage "https://tools.dhruvs.space/bmm/"
  url "https://github.com/dhth/bmm/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "5788da0b773bec563d78b5db347e3f365057ec23878541c40fad87eafd226ee1"
  license "MIT"
  head "https://github.com/dhth/bmm.git", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    db = testpath/"bookmarks.db"
    system bin/"bmm", "--db-path", db, "save", "https://brew.sh", "--title", "Homebrew", "--tags", "packages,cli"
    output = shell_output("#{bin}/bmm --db-path #{db} list --tags packages --format json")
    bookmarks = JSON.parse(output)
    assert_equal ["https://brew.sh"], bookmarks.map { |bookmark| bookmark.fetch("uri") }
    assert_equal "Homebrew", bookmarks.first.fetch("title")
    assert_equal "cli\npackages\n", shell_output("#{bin}/bmm --db-path #{db} tags list")
  end
end
