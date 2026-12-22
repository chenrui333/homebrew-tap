class Hauler < Formula
  desc "Airgap Swiss Army Knife"
  homepage "https://docs.hauler.dev/docs/intro"
  url "https://github.com/hauler-dev/hauler/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "3a4beb51ffd3b5a3be30780501ce84750706e1a2ddafaf6ad04e84ae5203089a"
  license "Apache-2.0"
  head "https://github.com/hauler-dev/hauler.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7d620decb0caf345cfe7543c7629513366b2b45c28c00ce899b0b6a55b5e7d70"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "db238d27c628c324aa57247bf6af23031bc2f3a823811c35fc3f5fa0175e78d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "811fb024d8ac58f9ccea857b9cc4e0b83514a6b21f6d20c636ff2687a5e84444"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e6ec99fad313917228f4f2e1a0c83e0e7035677c3f0c213026a1a844c3f7a2c9"
    sha256 cellar: :any,                 x86_64_linux:  "548c416b11ade8fd0c6e38a676afa832ec72cb336fcb11b8afd03d971226d9fe"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X hauler.dev/go/hauler/v2/internal/version.gitVersion=#{version}
      -X hauler.dev/go/hauler/v2/internal/version.gitCommit=#{tap.user}
      -X hauler.dev/go/hauler/v2/internal/version.gitTreeState=clean
      -X hauler.dev/go/hauler/v2/internal/version.buildDate=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/hauler"

    generate_completions_from_executable(bin/"hauler", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hauler version")

    assert_match "REFERENCE", shell_output("#{bin}/hauler store info")
  end
end
