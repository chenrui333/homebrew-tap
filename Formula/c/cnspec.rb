class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.23.0.tar.gz"
  sha256 "b2d15d0f60c85d545abf071f444aa614d610d6433cab087fd0358e0a1af1fa47"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "63bfd6bfd9a1d23f7c71af259ee15fd8450e070efa0ca9354e251b8e639d5ae2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1266449c5165e1cdc8563f5dfda4810314c6db20f4e24318f3bf1bbd7c5b70f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9a58a0e9a113158e563dc944fd7b638655c75c2d143791fc24a0045aa64ed9c3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "79241709e2996e4301b40dd4ad3bb4864b29100b8e8456fa3c3951f26329ec94"
    sha256 cellar: :any,                 x86_64_linux:  "7a8422b2a5c20b2553959f70eb968beda71e6b10abfa7d832abc5253aa6e1c2c"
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
