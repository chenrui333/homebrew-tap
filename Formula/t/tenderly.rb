class Tenderly < Formula
  desc "Debugging, monitoring & tracking smart contract execution"
  homepage "https://github.com/Tenderly/tenderly-cli"
  url "https://github.com/Tenderly/tenderly-cli/archive/refs/tags/v1.7.4.tar.gz"
  sha256 "73c9d51bd24da94935edc2efed39a5ba677613f7202c82c057efa5e4707ba8aa"
  license "GPL-3.0-only"
  head "https://github.com/Tenderly/tenderly-cli.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "46324a38599846439a4ceda55d0e15f2ae1af2e4afc119be0ade5be2223fd9ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "62356ce4ff7ed8a42883410967b293b287f5ada6eff598c372f297cef1ed07d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "62356ce4ff7ed8a42883410967b293b287f5ada6eff598c372f297cef1ed07d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5542da39db0a55782d75744574dccbc9f97dd73c8e509b62a06575e7bf32fffd"
    sha256 cellar: :any,                 x86_64_linux:  "7c79dea4f06b551203d3ead3de8abcf64458da641703af43a401ff7f755e9389"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"tenderly", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tenderly version")

    output = shell_output("#{bin}/tenderly init 2>&1", 1)
    assert_match "configuration was not detected", output
  end
end
