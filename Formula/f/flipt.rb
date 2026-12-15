class Flipt < Formula
  desc "Enterprise-ready, Git native feature management solution"
  homepage "https://flipt.io/"
  url "https://github.com/flipt-io/flipt/archive/refs/tags/v2.14.3.tar.gz"
  sha256 "4991f09d262bea8d6bc04d92b3aad15f4ad245ca014ed085fc0b1273abaae7e8"
  # Fair Core License, Version 1.0, with a future MIT license.
  license :cannot_represent
  head "https://github.com/flipt-io/flipt.git", branch: "v2"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9a865dcf1ccfa3f75bacd5d683dc8366d6c062e18df6060ac43d9de6e3ff73d1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8ecc30be5a6298b99bb144953166071f23d5df3e67e07f4b21dead431a414455"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "eecfa4bd9d37aad97da9260593e4ec9d0e6577e0ed1f1e291453efc0f7e2d19b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ae69dfeccc01c922f5f7bf22c0d3f74510347d79fbf436cd8e5a39a046e38d01"
    sha256 cellar: :any,                 x86_64_linux:  "bc2a2b04b1dbffa75e9d405ea95a70402d76ad9ae7ba4e432350c25382f25549"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/flipt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flipt --version")

    cfg = testpath/"config.yml"
    system bin/"flipt", "config", "init", "--force", "--config", cfg
    assert_match "storage:\n  default:\n    backend:\n      type: memory", cfg.read
  end
end
