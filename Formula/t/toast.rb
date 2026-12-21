class Toast < Formula
  desc "Terminal-based text editor with integrated language servers"
  homepage "https://github.com/paradise-runner/toast"
  url "https://github.com/paradise-runner/toast/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "b9fd839fb238f0f94c18f5a0e70faecd83623f3cc3961d73d0c510de6381dd5e"
  license "MIT"
  head "https://github.com/paradise-runner/toast.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bcd6ddae6ed912d41d671b4cee3ecd76098d543959b28f39bc92c0816ff6736c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fbd3100feddc68d3c561580df6998dcd3d1fb9a47139239459eba0d66b0dac0b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e7da3273bf306796a4d9e8a958a0d7d53a121c79e71c4987e55c94beb67addde"
    sha256 cellar: :any,                 arm64_linux:   "3d184d76a933d13e7d8a9bfda67d5480e98beb2f3bc28e14a545250d74913278"
    sha256 cellar: :any,                 x86_64_linux:  "86bd076b6530120da700b3f4a8ece976e7d01b0dba3617ed3c5e3c04c2ab3271"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}"), "./cmd/toast"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/toast --version")

    output = shell_output("#{bin}/toast migrate-theme vscode #{testpath}/missing.json 2>&1", 1)
    assert_match "reading VSCode theme", output
  end
end
