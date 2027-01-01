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
    manifest_sha256 "ccc8af46b802c74524dd7081dc5acbff9c65c258dcabe01d495b798de3df70d3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2711b1447ed72a2c58058bad24ce161b10016e7f38af592464a23ea0ae029356"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2711b1447ed72a2c58058bad24ce161b10016e7f38af592464a23ea0ae029356"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "fdfcae3499ba099d82c94ba61c13504d2e8670b7523ebc1b6f54be12214dc5c9"
    sha256 cellar: :any,                 x86_64_linux:  "b01a2a65d22edc18d8e0e910f3b45a045b84db24e979ed3f5db3d4a077f8eca1"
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
