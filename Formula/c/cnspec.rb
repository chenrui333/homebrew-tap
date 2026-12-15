class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.22.0.tar.gz"
  sha256 "4d4457b53bcca475d6d016eb09b3a96027e8aa8fc0e86a19f1bd01168e510580"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bb2e4a3780dfeceadd24bb6336294747d3f18d89fa1aafbad593f56de65bf06c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "223983d204292ea6ed4344bd571607a0d7c570c516cfcd94de404162e2647c00"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "35c0665ab5e758240449cd2c9c06f051a157be8ac858ad6ac7aaabaac709b27b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "81710bb76c347fc1af32aef038aa0701fd2e01241a027ca1fb13b538812ede07"
    sha256 cellar: :any,                 x86_64_linux:  "a95ba24f2a9c2fe32392a830a42fc5f6e2097d230d19c621271ba4962150bc9e"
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
