class Sqd < Formula
  desc "SQL-like document editor"
  homepage "https://github.com/overthinkinglabs/sqd"
  url "https://github.com/overthinkinglabs/sqd/archive/refs/tags/v0.2.4.tar.gz"
  sha256 "aef2fd485ae2af4c0da84723cd8b3b3adad2e32ffbaba198b0c01cbd28aac0f1"
  license "MIT"
  head "https://github.com/overthinkinglabs/sqd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4572fd61c87a2d0f563efa5fe0b63271c776d3d96d4c6aa5989b56ad0c0ff3d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "dcad3fa83c0a9af3998d27a52d79ca059fe37d97e54e34f9316d8050da05fc2e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "dcad3fa83c0a9af3998d27a52d79ca059fe37d97e54e34f9316d8050da05fc2e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "96dec23646900a51fb1fb6b2fda7cad5cb5e853044a42ee600a0656e661d8553"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "bcbd2770887a6764f1f1df1dc8e04e4a49160cf2c349697dedbee5b0e4d38512"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", *std_go_args, "."
  end

  test do
    (testpath/"sample.txt").write("alpha\nbeta\n")
    output = shell_output("#{bin}/sqd \"SELECT content FROM *.txt WHERE content = 'alpha'\"")
    assert_match "alpha", output
    assert_match version.to_s, shell_output("#{bin}/sqd --version")
  end
end
