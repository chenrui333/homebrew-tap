class Haloy < Formula
  desc "Manage deployments on your own infrastructure"
  homepage "https://haloy.dev/"
  url "https://github.com/haloydev/haloy/archive/refs/tags/v0.1.0-beta.81.tar.gz"
  sha256 "f2621a2934eadb9e4a01b1b52d7e6d24f6fc799ec7a8e5e3284448b566911123"
  license "MIT"
  head "https://github.com/haloydev/haloy.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-beta\.\d+)?)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bcb22d9c5920081e48a01db1f3781278b3b7cc85452d2c8262482f4bf40e6f47"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6d2638148972ad04251e86eb6576d0617ab66a2f17f42a29463bc194c7dad93f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6d2638148972ad04251e86eb6576d0617ab66a2f17f42a29463bc194c7dad93f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9a3e71acc04d542d91206bd66dc4f1677eb432de192b9ba555ccf989801324ac"
    sha256 cellar: :any,                 x86_64_linux:  "41e8170c36e29d6c8d89ee11a92797befb177029c3d679b65f63558f99064397"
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
