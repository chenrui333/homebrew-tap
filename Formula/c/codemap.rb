class Codemap < Formula
  desc "Generate a brain map of a codebase for LLM context"
  homepage "https://github.com/JordanCoin/codemap"
  url "https://github.com/JordanCoin/codemap/archive/refs/tags/v4.11.0.tar.gz"
  sha256 "f429c5c4f66acef885f92b026dfb893ef36ffabc12441647624e9e385eabc701"
  license "MIT"
  head "https://github.com/JordanCoin/codemap.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b84bf5976eabf34941b4f5b8fe4d8160160797d3c79a668906ce08d78404e42f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "68bba65a574da45cb5a8eeb15558d426c92df2149e935efb4c00e456e0db83be"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "68bba65a574da45cb5a8eeb15558d426c92df2149e935efb4c00e456e0db83be"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "7b9e2073d58a44109da723153aa9837d29808cc750d2957841d1a79253db2e92"
    sha256 cellar: :any,                 x86_64_linux:  "ed5e5d44ea38e55f9ea8cfb6418e25abd58fea78d8754e6df157e7132042a2a7"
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
