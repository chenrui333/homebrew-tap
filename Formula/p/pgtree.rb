class Pgtree < Formula
  desc "Display the process hierarchy around processes that match a search"
  homepage "https://github.com/joknarf/pgtree"
  url "https://github.com/joknarf/pgtree/archive/refs/tags/1.1.13.tar.gz"
  sha256 "8e37a78b3faa8538e8424066ece347fd0727888514f0cbeabc18ef7338e7f331"
  license "MIT"
  head "https://github.com/joknarf/pgtree.git", branch: "master"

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
