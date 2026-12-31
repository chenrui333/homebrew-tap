class Haloy < Formula
  desc "Manage deployments on your own infrastructure"
  homepage "https://haloy.dev/"
  url "https://github.com/haloydev/haloy/archive/refs/tags/v0.1.0-beta.80.tar.gz"
  sha256 "757e9b7ee39489925fcf2e4d178e7727b73b7d52ce760db4738586be4db0cea7"
  license "MIT"
  head "https://github.com/haloydev/haloy.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-beta\.\d+)?)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d928783040e5283263c3ecf78a180af1acba2aac2d64d188f79e84c78e526ab2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a4767f1afea00d46a96c916cdb49990ae26e694cd62b0ba22d30b02d2dc3291e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a4767f1afea00d46a96c916cdb49990ae26e694cd62b0ba22d30b02d2dc3291e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4e3cd880e1676cc0282d86b722835bb5e22139dec5614400527da9a45ef72268"
    sha256 cellar: :any,                 x86_64_linux:  "2a4400c2759cc14f7f4e5a84497d8a23668b3c9f754fddaacc2ac52f78da5476"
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
