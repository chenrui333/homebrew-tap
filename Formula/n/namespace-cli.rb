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
    manifest_sha256 "0955ea1704b1688d896db00eeb7031d646f06abe77b159d1d89e6cf83a92e44b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d80ede12bb85054d23487fc0803355f756496a8f5ef8d01a005e65c7bd31a972"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d80ede12bb85054d23487fc0803355f756496a8f5ef8d01a005e65c7bd31a972"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ac6eddb49e1d4e83440e9b2579ad77673caafd67fb86e096f77136de9ff4abf6"
    sha256 cellar: :any,                 x86_64_linux:  "f87714c9357fecdcaba30bf196993812a483908719657645953633791e1e8ab7"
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
