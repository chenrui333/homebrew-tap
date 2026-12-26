class Daff < Formula
  include Language::Node::Shebang

  desc "Diff, patch and merge tables in CSV and other formats"
  homepage "https://paulfitz.github.io/daff/"
  url "https://github.com/paulfitz/daff/archive/refs/tags/v1.4.2.tar.gz"
  sha256 "1e135c44b5dbfcf2de821f4a5b2e8c5f8906a242e9019dd5a3b7ba4b1ab1051b"
  license "MIT"
  head "https://github.com/paulfitz/daff.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a399fd43afd59183b448103efa244655b10ee70cab4c62d7e258366b3082335b"
    sha256 cellar: :any_skip_relocation, all: "ab140b3c3238ca351bf8c5d5d903e844eb89f77b1dc309f5ae0f28175e4372a7"
  end

  depends_on "haxe" => :build
  depends_on "node"

  deny_network_access!

  def install
    system "make", "js"
    rewrite_shebang detected_node_shebang, "bin/daff.js"
    bin.install "bin/daff.js" => "daff"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/daff version")

    (testpath/"old.csv").write <<~CSV
      id,name
      1,ale
      2,cider
    CSV
    (testpath/"new.csv").write <<~CSV
      id,name
      1,ale
      2,perry
    CSV
    system bin/"daff", "diff", "--output", "patch.csv", "old.csv", "new.csv"
    assert_match "->,2,cider->perry", (testpath/"patch.csv").read

    assert_equal (testpath/"new.csv").read, shell_output("#{bin}/daff patch old.csv patch.csv").gsub("\r\n", "\n")
  end
end
