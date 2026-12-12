class NamespaceCli < Formula
  desc "Command-line interface for the Namespaces platform"
  homepage "https://github.com/namespacelabs/foundation"
  url "https://github.com/namespacelabs/foundation.git",
      tag:      "v0.0.610",
      revision: "94c1b6080b80e8d1e4d3279bc519483a9b0a8234"
  license "Apache-2.0"
  head "https://github.com/namespacelabs/foundation.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "eb283ef613f08f34dc02189e59a5c3533063a8636e20200b64031c5c77463662"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "12ab09c3e430ce26b11520b7ca816b6da984bd151fd1f553f7f1e8b2636c4eed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "12ab09c3e430ce26b11520b7ca816b6da984bd151fd1f553f7f1e8b2636c4eed"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "07accf8c80dc19c44588e5799e836047ec62cb94db0a115e5bf74ffd8498b67c"
    sha256 cellar: :any,                 x86_64_linux:  "bd9d5a65d30a107c5e7ece4b399cd28ea0f768c7a8b1ba94f5134423d70e23f4"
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
