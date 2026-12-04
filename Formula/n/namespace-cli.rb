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
    manifest_sha256 "86d1e7bebcb4d5748fdf95bf5dae76b030689cb79cd2d48c7a2578849e0b2f5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d62502bd25535ee45300a0134f83ecbf4b96c6905c8d756e033343066b634fc7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d62502bd25535ee45300a0134f83ecbf4b96c6905c8d756e033343066b634fc7"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0e7f8d11d53e88bec78b2769a9e8fb28fd399a8760560e2a4a9b183a8c0b4779"
    sha256 cellar: :any,                 x86_64_linux:  "bcfda86c0dd94a803fb7e1e8ff71f2a9c3a498552a1a2289ee986b099938935e"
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
