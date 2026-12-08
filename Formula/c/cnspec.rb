class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.18.0.tar.gz"
  sha256 "a48fe25f9f218e4630bac6fd981641d7c622d6a87dfec8548d97aea4c8ce800a"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ec95c4e8c62a38f3ce716c3e4259edfcebe64bfb2456bd45b49690ff0f7cad10"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "873999e11c75a7e72f85dfa4ebc1d6a66359a01a0bd2c4d90da508862fa12621"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "960d23435fbbcc927c2ecb6813b56ffcbda57ba6c321789f1ae38068f99a667a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0b147209d9709c8e7d7f84fc132a3d5ceb2b6c9bcc9509563d36e475ce965215"
    sha256 cellar: :any,                 x86_64_linux:  "9d6e371618dee7ac5f9e5e038024fe646854e6fbd106a7322bdcfffee4df073a"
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
