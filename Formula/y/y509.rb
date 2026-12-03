class Y509 < Formula
  desc "Inspect and validate X.509 certificate chains"
  homepage "https://github.com/dyokto/y509"
  url "https://github.com/dyokto/y509/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "67b34ecd76bde828429c83236504a4c5d3c47f36093a79c1b2b27d004d590ce8"
  license "Apache-2.0"
  head "https://github.com/dyokto/y509.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5475da2cfc60d5d1e05cc40c10c71c48f58784f9087ed6a02ed0c3685ad699eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5475da2cfc60d5d1e05cc40c10c71c48f58784f9087ed6a02ed0c3685ad699eb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "27a36ae153b9d8713be5daaf07dc007429fd19a01b3d2c7f5559cde1c2279b2a"
    sha256 cellar: :any,                 x86_64_linux:  "867d7f5fe156192f157e935181432e9351fe9313a087cc917eac4c52fe097f9d"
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
