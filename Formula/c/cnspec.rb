class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.18.0.tar.gz"
  sha256 "a48fe25f9f218e4630bac6fd981641d7c622d6a87dfec8548d97aea4c8ce800a"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c1b9cd114fb916f682c20a562edc86a4d2494709639c3165634b4a61f0595068"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "30c67ef5d3873cbcd028471aeac9ad111dcdfc300982ceb069caee51615d2a72"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d8a9119fabea512ad8a0676dd0a295f4d6754bd246e01f82478baf1ecf5f861d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0f76f4d3d4fb71ba825332e0d1ad3f8f1841bb2b6c934fb7906d35406ad8d170"
    sha256 cellar: :any,                 x86_64_linux:  "44d055f4bdb44c91f21d5a7d64dd2d21e5322a7b53ba7671a400cd4bd0003f93"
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
