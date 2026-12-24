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
    manifest_sha256 "1a6d860eb681b9d70674d9445d2f97a63b23c49512009c84aa7945e0458d6131"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1123d38dbff313f150b173c8ccc59bbea85a1bcfeba3ced5e7c9b1a14624aba4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1123d38dbff313f150b173c8ccc59bbea85a1bcfeba3ced5e7c9b1a14624aba4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ecd800f9c00066923b81b2c6998ba0918885cd5dfc810d9c348578ef584e986e"
    sha256 cellar: :any,                 x86_64_linux:  "9bfd0aa68d9d28fb994233f00b38949c4ac6de7aae57a88da28b323b8a5f17cd"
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
