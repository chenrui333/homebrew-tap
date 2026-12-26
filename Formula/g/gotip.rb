class Gotip < Formula
  desc "Pick and run Go tests interactively from the terminal"
  homepage "https://github.com/lusingander/gotip"
  url "https://github.com/lusingander/gotip/archive/refs/tags/v0.10.2.tar.gz"
  sha256 "77451f3bb35954ed473620ab0b8848d32abb5535f8d31aeb83eb3d6bdc751d32"
  license "MIT"
  head "https://github.com/lusingander/gotip.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a48f7480a2db06e06ba9d510d0b9af02c00ffbe7b74aaabbe1416455df4d8e14"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a47499ae539fc2e9a2864e8fd40b2b6c04eb4db51f2e5f4c4297eb9424175fbe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a47499ae539fc2e9a2864e8fd40b2b6c04eb4db51f2e5f4c4297eb9424175fbe"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8bac4c9a1c98e49fb47a6913a2714ed922a6fc03159bb7a7d1f590790b38f7fa"
    sha256 cellar: :any,                 x86_64_linux:  "1cce5196c8ab5cb9a9282eda25ab2e6ee461f28f266eb2d532d8a7152da21db4"
  end

  depends_on "go"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/gotip"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gotip --version 2>&1")

    (testpath/"calc/calc_test.go").write <<~GO
      package calc

      import "testing"

      func TestAdd(t *testing.T) {
        t.Run("small numbers", func(t *testing.T) {})
      }
    GO
    files = JSON.parse(shell_output("#{bin}/gotip list --format=json"))["files"]
    assert_equal 1, files.length
    assert_match "calc/calc_test.go", files.first["path"]
    test_case = files.first["tests"].first
    assert_equal "TestAdd", test_case["name"]
    assert_match(/small.numbers/, test_case["subtests"].first["name"])

    assert_match "No test history found", shell_output("#{bin}/gotip --rerun 2>&1", 1)
  end
end
