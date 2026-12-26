class Pgtree < Formula
  desc "Display the process hierarchy around processes that match a search"
  homepage "https://github.com/joknarf/pgtree"
  url "https://github.com/joknarf/pgtree/archive/refs/tags/1.1.13.tar.gz"
  sha256 "8e37a78b3faa8538e8424066ece347fd0727888514f0cbeabc18ef7338e7f331"
  license "MIT"
  head "https://github.com/joknarf/pgtree.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5592e19259722b6867df4952ddcbe398e57bd718c1ccd337f32c80ca0053dd01"
    sha256 cellar: :any_skip_relocation, all: "69730bb206d6999c4dbea470ec658a4b9c700e9d5788154d9785d1572f4e5422"
  end

  uses_from_macos "python"

  on_linux do
    depends_on "procps"
  end

  deny_network_access!

  def install
    bin.install "pgtree/pgtree.py" => "pgtree"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    pid = spawn "sleep", "60"
    begin
      output = shell_output("#{bin}/pgtree -a -c -C n -p #{pid}")
      assert_match(/^>\s+#{pid}\s+\(.+\) \[sleep\] .*sleep 60$/, output)
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
