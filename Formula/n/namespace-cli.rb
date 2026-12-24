class NamespaceCli < Formula
  desc "Command-line interface for the Namespaces platform"
  homepage "https://github.com/namespacelabs/foundation"
  url "https://github.com/namespacelabs/foundation.git",
      tag:      "v0.0.614",
      revision: "1f67aa2710d1cf6150b79ef422fc64c0be670590"
  license "Apache-2.0"
  head "https://github.com/namespacelabs/foundation.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "67edfa8773d955878bf748e4678a37575def60efa0f3b8c26ae46a30f8f4ed81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1c544418ee4592cce5da82f3594d6a26ff97dcdf441b92e6c9fb29424f110bba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1c544418ee4592cce5da82f3594d6a26ff97dcdf441b92e6c9fb29424f110bba"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "60d900a7e72df370218ad87e173ae2780e0e3290b3c73a0cf63dd245b635ec39"
    sha256 cellar: :any,                 x86_64_linux:  "df0e590615c9a94254d25bc5717104fd2eed7e8e6beceb4d812e29d81f281185"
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
