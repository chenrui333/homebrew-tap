class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.16.0.tar.gz"
  sha256 "a7ed2c74974d2977bcf1fc0d25cb89cf2018b1388cede33e00ee99a5778674f1"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2463b9213aed1492b755fc05bed3d55e3ab4a0601af55d182bf01ff6e9bc6520"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "44d527066418ddf2c4f50e28aca39ea33b6ca43cf47bbc8ee68fee355ea048b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "32988f5acdcae0847182618fe646faad761bb93f165e8029c4b285ddcb75f622"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "29e50cdd13c7cacc1cfea51bc098055fbe894df09fee758ab4dc91999b9e1d33"
    sha256 cellar: :any,                 x86_64_linux:  "3c66fd88cd620ad90c3a7433e6a1931b3db2aff0749b182c8a61b9b0f0db426c"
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
