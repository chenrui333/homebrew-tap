class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.20.1.tar.gz"
  sha256 "2f21e592d70a5089b4d7006e9eeb45037bda87ad31b583d705d672a642939120"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b8d64f33e712ab3539a9c009be810abefbb66de8d456740380b3d95c9fb5f5dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "caa769eb7066a645f17d29cbd2c4822c03056aa83d653d0c2f8780a1c62ed960"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7463e7f6943fb2a538211814ca202e9093aa2fb71f352a4944dda3cbf274de17"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3fa36465504cbbf82a4e39b856c9332a27a7fad047d700db6ed7f64729808e7f"
    sha256 cellar: :any,                 x86_64_linux:  "d8df8773e0bb7522a4dc50652ec143150b5ff1153764bcde88f5a1396c35f971"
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
