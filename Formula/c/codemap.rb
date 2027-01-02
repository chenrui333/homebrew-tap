class Codemap < Formula
  desc "Generate a brain map of a codebase for LLM context"
  homepage "https://github.com/JordanCoin/codemap"
  url "https://github.com/JordanCoin/codemap/archive/refs/tags/v4.11.0.tar.gz"
  sha256 "f429c5c4f66acef885f92b026dfb893ef36ffabc12441647624e9e385eabc701"
  license "MIT"
  head "https://github.com/JordanCoin/codemap.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "42f35800fec0eefbed49837495681b6adeb5c7788d673dfeefc7d1d4402522fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7aa64334217f3a0e3457b7e07df099ac6c5ef4814623322a1385727dc93b1cd0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7aa64334217f3a0e3457b7e07df099ac6c5ef4814623322a1385727dc93b1cd0"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1414c03c45b4e9708c314e943840a88c171dac8ba693ae0cea23656aca428e09"
    sha256 cellar: :any,                 x86_64_linux:  "4e13b2a295ebd23a8a7b44bdcfe4c6f9959f0dc0fba418f76dc76fa89828c8bf"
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
