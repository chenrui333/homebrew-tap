class NamespaceCli < Formula
  desc "Command-line interface for the Namespaces platform"
  homepage "https://github.com/namespacelabs/foundation"
  url "https://github.com/namespacelabs/foundation.git",
      tag:      "v0.0.607",
      revision: "6cd544c6f132453b78f348fa499a4265bbefdefa"
  license "Apache-2.0"
  head "https://github.com/namespacelabs/foundation.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "af8c56e0d44d99c7ed810f1fe1763fedadc3f8c9d86f490a70c968698ffc16ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4f816f057b80796262da4374d9b21c562156f5aa835706a3828d700a4355857c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4f816f057b80796262da4374d9b21c562156f5aa835706a3828d700a4355857c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "dc84775b207b78c744ab1dc2552f19f2aca5d9f456a091d077545a8beae5b56f"
    sha256 cellar: :any,                 x86_64_linux:  "4aeb4d335a41bb8a9d776ed5234c75a247a7a68d994b5a602949aa4639ec4573"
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
