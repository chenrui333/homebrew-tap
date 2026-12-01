class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.16.0.tar.gz"
  sha256 "a7ed2c74974d2977bcf1fc0d25cb89cf2018b1388cede33e00ee99a5778674f1"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b0f8b6426398771c86af0e65ad41666244d4e1b3a8d66e2e9c7e16a2280abdfa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e8106fb60c6fcb188efbf5a65c4a618fcb2c66b8bfb9f1ff43df6fc4eaee11bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "17d413994bc46483e64185bbd7ae4ea8181eaa0cdd7b9b78386d79c34feebc48"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "861b5dea2077fce376bc3b85f73ff7a5d59d17b40c3ca446c6ceb49fd1057e32"
    sha256 cellar: :any,                 x86_64_linux:  "a6ba1849a377a49af9ee32fe65bf7c907b8915ee81c94b4d38b1f074b6a54a86"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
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
