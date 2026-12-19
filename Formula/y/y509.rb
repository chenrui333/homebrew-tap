class Y509 < Formula
  desc "Inspect and validate X.509 certificate chains"
  homepage "https://github.com/dyokto/y509"
  url "https://github.com/dyokto/y509/archive/refs/tags/v1.20.0.tar.gz"
  sha256 "63b12fc44834177e6be29d8bd4450e68702666df0eda66750c3d916d9091f5a8"
  license "Apache-2.0"
  head "https://github.com/dyokto/y509.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e1a448ee4fe76fa259d2d44c5f61d6a3ddbe7d9114740f6c029731966264d3a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "68c8b5c065dcd50e0c03c36fc44eb8c3170332d432df794ce871c323c38b00e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "68c8b5c065dcd50e0c03c36fc44eb8c3170332d432df794ce871c323c38b00e6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9cd7c10687376caf6a702dab051dbf8b788d87aae8b2ff1c43cdaf3c8f0e8529"
    sha256 cellar: :any,                 x86_64_linux:  "470c3e7f4e619352c77a556f4e24606863da5c3a51e771079bf7b9b9d3e2754d"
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
