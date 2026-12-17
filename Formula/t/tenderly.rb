class Tenderly < Formula
  desc "Debugging, monitoring & tracking smart contract execution"
  homepage "https://github.com/Tenderly/tenderly-cli"
  url "https://github.com/Tenderly/tenderly-cli/archive/refs/tags/v1.7.3.tar.gz"
  sha256 "ca6aa5cc2acd9f06cd4638945bdb7ba9ffcf2b6124a38533fafa07b654798f69"
  license "GPL-3.0-only"
  head "https://github.com/Tenderly/tenderly-cli.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3cf6c17cbacf0958b35f0e900cf6619486bb5b8d489d45d8f9a1d3f75dc7274e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b3ef2b4869c5465150eec2162cc140b2ad1be664896c2e7b350dbabd58e1b7d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b3ef2b4869c5465150eec2162cc140b2ad1be664896c2e7b350dbabd58e1b7d2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a9ad3329dfaa831d9a601095597e1928c2c62f8a7a72a9c0ec762b6ce9d18ba8"
    sha256 cellar: :any,                 x86_64_linux:  "f7784f3c41795731a1ed4df262bc87c1f49ad1023d73547172318a2cc8a9256b"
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
