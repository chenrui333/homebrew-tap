class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.24.0.tar.gz"
  sha256 "24bdcead980a33260e987b7be1221a8c0acd972b75769dbffe84b154db22d595"
  license "BUSL-1.1"
  revision 1
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c9791ce0a3ba3782ca9877e40f7997d3d114c025c17251f3dea91da0a8c87a0a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "dd915b6a8d7a3483f79e8c4c7096d4c43da5ad7dd65a4aeb23caeeaf8995ea0d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "07af12499cd1640edd9766092cdc94e5cd46e4c64c017ae4fb4ff48c76430a2d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0d6c63192cd66671a8d4bb323a4f34ee5f78e1bf67f0d31f49b2051737ec8d4d"
    sha256 cellar: :any,                 x86_64_linux:  "b1921e7ff4b304bc192872d0e49fd226f91b68beeceeab6d4bcee51cf39657fb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Otherwise every command may download a prebuilt release and run it in place of this build.
    # `cnspec update` still works on request.
    inreplace "apps/cnspec/cnspec.go", /^(\s+Enabled:\s+)true,$/, "\\1false,"

    ldflags = "-X go.mondoo.com/cnspec.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./apps/cnspec"

    generate_completions_from_executable(bin/"cnspec", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cnspec --auto-update=false version")

    output = shell_output("#{bin}/cnspec --auto-update=false policy list 2>&1", 1)
    assert_match "Error: cnspec has no credentials. Log in with `cnspec login`", output
  end
end
