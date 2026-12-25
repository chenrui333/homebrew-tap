class Gotip < Formula
  desc "Pick and run Go tests interactively from the terminal"
  homepage "https://github.com/lusingander/gotip"
  url "https://github.com/lusingander/gotip/archive/refs/tags/v0.10.2.tar.gz"
  sha256 "77451f3bb35954ed473620ab0b8848d32abb5535f8d31aeb83eb3d6bdc751d32"
  license "MIT"
  head "https://github.com/lusingander/gotip.git", branch: "master"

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
