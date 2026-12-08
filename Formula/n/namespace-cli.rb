class NamespaceCli < Formula
  desc "Command-line interface for the Namespaces platform"
  homepage "https://github.com/namespacelabs/foundation"
  url "https://github.com/namespacelabs/foundation.git",
      tag:      "v0.0.605",
      revision: "3ca5c687fc43c85e58fcad5410ea180638b2a67d"
  license "Apache-2.0"
  head "https://github.com/namespacelabs/foundation.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7b53a4cda9a529aed3c25fe7592a92d9d6e4569e960023217eb0ffd9f998116f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "51f53c19d8f24cd2d5465b89b61141bdf860e88e9629c984a9055dde33252304"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "51f53c19d8f24cd2d5465b89b61141bdf860e88e9629c984a9055dde33252304"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "803d3f57115dd296b8f11e74afc09f45b87dab15be3b5b4d657f2e93d96615e8"
    sha256 cellar: :any,                 x86_64_linux:  "bd2ac7997c585b756dabcf29bbde3a102e08f69361a8ad88cefd4b60d12b7088"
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
