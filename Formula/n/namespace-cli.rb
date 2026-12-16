class NamespaceCli < Formula
  desc "Command-line interface for the Namespaces platform"
  homepage "https://github.com/namespacelabs/foundation"
  url "https://github.com/namespacelabs/foundation.git",
      tag:      "v0.0.611",
      revision: "4c3877438d85583d197b6f2d6079e01e1884ad39"
  license "Apache-2.0"
  head "https://github.com/namespacelabs/foundation.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "aea67c54b0d87cf5310f2e116811dfcd136cb1dc6fe2075d98535bdaf0d92194"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "eed672ec27f5dd2332b0e06690484208f939fe443f971a8abba440be275fa8ca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "eed672ec27f5dd2332b0e06690484208f939fe443f971a8abba440be275fa8ca"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "db8aac70abc782266510af3810a483e333ac152c4380185722eace7a230e2637"
    sha256 cellar: :any,                 x86_64_linux:  "4cd45ec98571fded7883925dd1dfc755cf863e48b8b6009234ab0a55d60a90cd"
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
