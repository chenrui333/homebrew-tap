class Toast < Formula
  desc "Terminal-based text editor with integrated language servers"
  homepage "https://github.com/paradise-runner/toast"
  url "https://github.com/paradise-runner/toast/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "5773d7de234eb2a94ffc15016d4eaea83e7b274140327cfb6c0a596926077b78"
  license "MIT"
  head "https://github.com/paradise-runner/toast.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "21dd7324eb581838a91d583fa2386761995d2f18580810d9f8784134d4dc2322"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d6fa65e91acc111a564e78505e5a700d2e28b2fa9017651e057d1407a913db75"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "11999f40e68e37dc6ecc0321c769d867fd20f9576139902467896017a96ba509"
    sha256 cellar: :any,                 arm64_linux:   "ef98bfd5c39bc3a2bdfc67c34045eb3f924f41d30e66e88bebd1b4f9d82a908a"
    sha256 cellar: :any,                 x86_64_linux:  "655d0b71b0b42a04c75b39ab2292fea98599d0bea7ea8f345abacfaf14c749e5"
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
