class Haloy < Formula
  desc "Manage deployments on your own infrastructure"
  homepage "https://haloy.dev/"
  url "https://github.com/haloydev/haloy/archive/refs/tags/v0.1.0-beta.79.tar.gz"
  sha256 "8ecc26a4bb0739f71bd39df3b5c7e12c6dbec3ae596f0a39804dd41b3446986a"
  license "MIT"
  head "https://github.com/haloydev/haloy.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-beta\.\d+)?)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "35d0be71c4cc4f9f8e53eb971e235491171f07c3b039f0ddfe6bdf4d98e44bd5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "35d0be71c4cc4f9f8e53eb971e235491171f07c3b039f0ddfe6bdf4d98e44bd5"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "35d0be71c4cc4f9f8e53eb971e235491171f07c3b039f0ddfe6bdf4d98e44bd5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "aec143304c5cdbd3d31d5976665e47f751685c7875b3476dd99080dd1d5cce41"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "419b90adb218c6c16156ab7eda94c9e9d3459dad95c26fa0545a0075459f7c32"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/haloydev/haloy/internal/constants.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/haloy"

    generate_completions_from_executable(bin/"haloy", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/haloy version")

    (testpath/"Dockerfile").write "FROM scratch\n"
    (testpath/"haloy.yaml").write <<~YAML
      name: "my-app"
      server: haloy.yourserver.com
      domains:
        - domain: "my-app.com"
          aliases:
            - "www.my-app.com"
    YAML

    assert_match "Config file 'haloy.yaml' is valid!", shell_output("#{bin}/haloy validate-config 2>&1")
  end
end
