class Y509 < Formula
  desc "Inspect and validate X.509 certificate chains"
  homepage "https://github.com/dyokto/y509"
  url "https://github.com/dyokto/y509/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "67b34ecd76bde828429c83236504a4c5d3c47f36093a79c1b2b27d004d590ce8"
  license "Apache-2.0"
  head "https://github.com/dyokto/y509.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fb896486278cb3eab79c4abbe8581166b69f081df6ff7f26ba704e5d30bd9c69"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b4e8c937399ce7156fc8b2fd5f1461f8514418141f971c1312af9c1a7abe3d5d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b4e8c937399ce7156fc8b2fd5f1461f8514418141f971c1312af9c1a7abe3d5d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "435dd3e3f694f8e7f1fb83b301a27d8f6d290a608f6656b2c578a3af46313e95"
    sha256 cellar: :any,                 x86_64_linux:  "7706b79dae78077128d04515f1e27532c05c048b895436ce0890756d6f24031c"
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
