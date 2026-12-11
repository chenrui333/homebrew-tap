class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.20.1.tar.gz"
  sha256 "2f21e592d70a5089b4d7006e9eeb45037bda87ad31b583d705d672a642939120"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7202f4e75e400dabcf30c0f9c5f8d746f21532362389998cc1e326a42505436a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7ac30a95549dd01e4e9659d7a3751b5675a32cd3ccdf3ede6489f6b67d473950"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "917e8ce39e095aab3c1e4bbb3af5d9713d3d2374a745aca51b29231de3c3ff1e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a3ea277937aee56d34b3693aed8452d7db5c453754ed64ee745a9a0b83e45486"
    sha256 cellar: :any,                 x86_64_linux:  "9eefb33cae537c75f3090f2b988343fbe689b16e5e502c7ae80b284bba27fb30"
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
