class NamespaceCli < Formula
  desc "Command-line interface for the Namespaces platform"
  homepage "https://github.com/namespacelabs/foundation"
  url "https://github.com/namespacelabs/foundation.git",
      tag:      "v0.0.603",
      revision: "5498e74c621b78bec0d9cc1e191bfe3c6f018e0e"
  license "Apache-2.0"
  head "https://github.com/namespacelabs/foundation.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3026de96473bf46f9daea3c8bf67ab8a4ae774e44b57ff02b7695d593689eb96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c6b8214b65a13f1618627673c51a55b45d52fd5ecfdcbe24ed4504e750dc77ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c6b8214b65a13f1618627673c51a55b45d52fd5ecfdcbe24ed4504e750dc77ee"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9a0344c23530fb4fa95aca1c5eec384242f223115622b92595cb407ccea7fecc"
    sha256 cellar: :any,                 x86_64_linux:  "6f1807f81c6c459fe99433b8193be49dd10b95c5020c2f066ccc67068daee37f"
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
