class Y509 < Formula
  desc "Inspect and validate X.509 certificate chains"
  homepage "https://github.com/dyokto/y509"
  url "https://github.com/dyokto/y509/archive/refs/tags/v1.19.0.tar.gz"
  sha256 "2882babe33d0023bbbd5d7a00ca52b6490ce5d2b7ec4b6ad388a89f553ba1ee3"
  license "Apache-2.0"
  head "https://github.com/dyokto/y509.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4f76f5d20c38a60382a3e902c582595c32c9b8986802236e5be7fc729122df2f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f9f99e27992603292d9bf9ff1e0ad61a432a5b51a6dbd04660b76aaec043c359"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f9f99e27992603292d9bf9ff1e0ad61a432a5b51a6dbd04660b76aaec043c359"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3defe785683f7ae65910edcb3132359ea738b5e792312a6f1a0ebdebe6ffe98e"
    sha256 cellar: :any,                 x86_64_linux:  "38a608c03faa52bdd1f424fd816dec498ae741c761d23817b773c181135047d4"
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
