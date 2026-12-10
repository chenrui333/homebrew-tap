class Reeve < Formula
  desc "Local web development stack manager"
  homepage "https://github.com/yetidevworks/reeve"
  url "https://github.com/yetidevworks/reeve/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "48f38b4a4a6a1e3e4da77f29ac97e4f65637ac7199d007cfbde9fdaec0273c63"
  license "MIT"
  head "https://github.com/yetidevworks/reeve.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "22b036a49aa8511ea7d4c278fd2aae909c780095de26b5d8048a8808ae6d487e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "92c78500de9e3e7aacbbf8f06a180e1b78a928e833c4ab418240e1f8a2bbf2ba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0a771028e9179d4acc4dec55a9a8800bfa520b2d60b40a5f5d6461622664b282"
    sha256 cellar: :any,                 arm64_linux:   "dd5adb92abf8c60cfa335c75844c50e40a25ca8190465f7b3feccbf017b66e42"
    sha256 cellar: :any,                 x86_64_linux:  "676490345916eb20fa49252aac9fe40a7c4cfed45a684694ea1caf9e226b2440"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/reeve")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/reeve --version")
    assert_match "No PHP versions installed", shell_output("#{bin}/reeve php list")
  end
end
