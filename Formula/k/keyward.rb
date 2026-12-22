class Keyward < Formula
  desc "Manage SSH keys and audit SSH configuration"
  homepage "https://github.com/gateway-of-last-resort/keyward"
  url "https://github.com/gateway-of-last-resort/keyward/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "ca3aca5beffc7febd0cea37e56722103aa4783c17e4a07fbbfe764db406aaef4"
  license "MIT"
  head "https://github.com/gateway-of-last-resort/keyward.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "98dacf2f3433ac7d722e34053dd362b9d62a554eff08564829c3bde1bfdfbd20"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "81cf48e17bd4f1e007a1bb5e504ad404487825c2beafdbf883201bd246eec4ba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "81cf48e17bd4f1e007a1bb5e504ad404487825c2beafdbf883201bd246eec4ba"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a162711635906459f51fd84005b9bb072995102db00c79962edae2fbfde6e2f8"
    sha256 cellar: :any,                 x86_64_linux:  "0dc0f05c7b49163341035b2849eab2edb05699b28951954628d7c49cd7c0b38e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/keyward"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/keyward --version")
    (testpath/".ssh").mkpath
    assert_empty JSON.parse(shell_output("#{bin}/keyward list --json"))
  end
end
