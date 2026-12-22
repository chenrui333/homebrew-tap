class NamespaceCli < Formula
  desc "Command-line interface for the Namespaces platform"
  homepage "https://github.com/namespacelabs/foundation"
  url "https://github.com/namespacelabs/foundation.git",
      tag:      "v0.0.612",
      revision: "325e324ff010a81cb0e4b513b101c02104b5fcd0"
  license "Apache-2.0"
  head "https://github.com/namespacelabs/foundation.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "184728b35fc6823c95768fb2c2716e7f3a163ffccd3a0407b5bd2fd72bf03c1f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ecc51153b381e58c08d409aecfc8858d79164b153fb1b3b25fc056c439b7392b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ecc51153b381e58c08d409aecfc8858d79164b153fb1b3b25fc056c439b7392b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "fcb484bb99611fc59deb99317d6d2b40cb6838eba59f3bbdb353dc9ea9f474ee"
    sha256 cellar: :any,                 x86_64_linux:  "cb2880fb19e7e2f4ae2f2efe2828abcffe9de01bf3d4ecfd830eb8d274b1e3da"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X namespacelabs.dev/foundation/internal/cli/version.Tag=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"nsc"), "./cmd/nsc"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nsc version")

    assert_match "not logged in", shell_output("#{bin}/nsc list 2>&1", 1)
    assert_match "not logged in", shell_output("#{bin}/nsc registry list 2>&1", 1)
  end
end
