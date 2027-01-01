class NamespaceCli < Formula
  desc "Command-line interface for the Namespaces platform"
  homepage "https://github.com/namespacelabs/foundation"
  url "https://github.com/namespacelabs/foundation.git",
      tag:      "v0.0.615",
      revision: "48957222395b6daa30929f6bc5caec563b2a7414"
  license "Apache-2.0"
  head "https://github.com/namespacelabs/foundation.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "53869017cd6c9137e8a32168465e3852c9aa36aaacde734e3302119ece1fc24c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3ffa39ee271880873d90e590508e820a30832bb29fa2691554f6772a0f161a9c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3ffa39ee271880873d90e590508e820a30832bb29fa2691554f6772a0f161a9c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "39e5daf4b370324dc1caefa2a25e180d76c2fa7d8c2be01f6045bc409083540f"
    sha256 cellar: :any,                 x86_64_linux:  "ede8dd41337537aecba5e03d0269d58d5a2b1f94c1c08c27b4c2233f221592e2"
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
