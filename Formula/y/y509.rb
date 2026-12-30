class Y509 < Formula
  desc "Inspect and validate X.509 certificate chains"
  homepage "https://github.com/dyokto/y509"
  url "https://github.com/dyokto/y509/archive/refs/tags/v1.21.0.tar.gz"
  sha256 "fa2aeaba09e053233abc31e9dfaecc9d908c55c8225ab186a0fb2d73b02f607d"
  license "Apache-2.0"
  head "https://github.com/dyokto/y509.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c37762ece758d5b00b27b55b2676b45ae821445edaafcf63a5186c2bac682681"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a0b94a2ccd8d1ea512bc8efaae8163902544d36a9c8d3ff2914e58b96f9ae1cd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a0b94a2ccd8d1ea512bc8efaae8163902544d36a9c8d3ff2914e58b96f9ae1cd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d476d230e89b3edeee4be2d5f689ad6e2c4292090fe21cadac36ab1056626d91"
    sha256 cellar: :any,                 x86_64_linux:  "2b93d1e70bb4d1eb2ce053a4263c459fb37d1835471a84719a2ce174bf41cf69"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/dyokto/y509/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/y509"
    generate_completions_from_executable(bin/"y509", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/y509 --version")
    (testpath/"invalid.pem").write("not a certificate\n")
    output = shell_output("#{bin}/y509 --input #{testpath}/invalid.pem 2>&1", 1)
    assert_match "certificate", output
  end
end
