class Codemap < Formula
  desc "Generate a brain map of a codebase for LLM context"
  homepage "https://github.com/JordanCoin/codemap"
  url "https://github.com/JordanCoin/codemap/archive/refs/tags/v4.12.1.tar.gz"
  sha256 "8a56ee20a3bef9fddecdbc5096f289a631b051b60076027d0e52d1a5ac06150c"
  license "MIT"
  head "https://github.com/JordanCoin/codemap.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d4e087e7cfe453b4032ee68d9fe301b51b3c3c456bf50f4705a263ef5c507abd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9a23b755b580d93f0db2920ee0f1c2c5ad7c17aadcb6e52f3ab92c42b977188c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9a23b755b580d93f0db2920ee0f1c2c5ad7c17aadcb6e52f3ab92c42b977188c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "19d2c5583cf412f4ec92dfa345494afdbbeef3cda616a329d9017af590296e39"
    sha256 cellar: :any,                 x86_64_linux:  "0e9ef90bf4ce5ac4c55c05fa6c01d7f33ddec2796a47960f29e2503306f83d2f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"hello.go").write <<~EOS
      package main
      func main() {}
    EOS

    output = shell_output("#{bin}/codemap --json #{testpath}")
    assert_match "\"path\":\"hello.go\"", output
  end
end
