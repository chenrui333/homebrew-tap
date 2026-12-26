class Bmm < Formula
  desc "Command-line and TUI bookmarks manager"
  homepage "https://tools.dhruvs.space/bmm/"
  url "https://github.com/dhth/bmm/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "5788da0b773bec563d78b5db347e3f365057ec23878541c40fad87eafd226ee1"
  license "MIT"
  head "https://github.com/dhth/bmm.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fd19732feaad001bdffa17a681412ca5ecb886fe3be2b3dbebce34d5e9d42394"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f013f138cdda0b4d9e8df6d7f925a9bef38126dd159e670b603489cdcd6a2c86"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5595498939b3a8497bb6ef324899ca7dac71a2f3226db18632d75578023484b1"
    sha256 cellar: :any,                 arm64_linux:   "d98f1c6c0fddde973d625f7eb8d0147bee2adff20da1d62fef4ce5f774b86961"
    sha256 cellar: :any,                 x86_64_linux:  "461033ac19b45b98ebcf4ca612b7ced2e2b84a92be7b937f9d60a00b6e1d2706"
  end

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
