class Codemap < Formula
  desc "Generate a brain map of a codebase for LLM context"
  homepage "https://github.com/JordanCoin/codemap"
  url "https://github.com/JordanCoin/codemap/archive/refs/tags/v4.12.1.tar.gz"
  sha256 "8a56ee20a3bef9fddecdbc5096f289a631b051b60076027d0e52d1a5ac06150c"
  license "MIT"
  head "https://github.com/JordanCoin/codemap.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9e21c5be1557f0dac5252658ca95d5128665aee6413b54da52d85e86df45ebcc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7d1a47507fbca63b1b2cfffd596cb8838358f5b4433be6d8f1f86269519c39a9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7d1a47507fbca63b1b2cfffd596cb8838358f5b4433be6d8f1f86269519c39a9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "da82dff876409ae69bb43993c2fae49c811da4cff628fe57b559a518a2bedb76"
    sha256 cellar: :any,                 x86_64_linux:  "a8e0af05fd4e1865ca563b93163822c325207ee8e09e70f6366538a7d29dabb3"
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
