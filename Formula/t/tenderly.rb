class Tenderly < Formula
  desc "Debugging, monitoring & tracking smart contract execution"
  homepage "https://github.com/Tenderly/tenderly-cli"
  url "https://github.com/Tenderly/tenderly-cli/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "ce953e2f9944f3f3729d62d708bef90ea235addf86da22bb715b3937b484b74d"
  license "GPL-3.0-only"
  head "https://github.com/Tenderly/tenderly-cli.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0e8e38a97162ed68c19e6d39bf8d65dd2940e2c3a653e507340c758f90e7d351"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "936fafd58687ab2afd8c0334eef3d31910c9711d96172e0ca2070316904e6473"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "936fafd58687ab2afd8c0334eef3d31910c9711d96172e0ca2070316904e6473"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a99d965cc59716d84216c8cfd10d2ca4b19d19cd1f41998fa019d2779c60a50d"
    sha256 cellar: :any,                 x86_64_linux:  "e34d48c9b600dd760d50f8997d4e49d45e3165002522ac5de2b8f42ce2a29c44"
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
