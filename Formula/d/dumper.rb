class Dumper < Formula
  desc "CLI utility for creating database backups"
  homepage "https://elkirrs.github.io/dumper/"
  url "https://github.com/elkirrs/dumper/archive/refs/tags/v1.17.1.tar.gz"
  sha256 "849c3ba66f6f33de84e761d3e06ab7b5f4e9bb21d96f6ee018ac2d57443ba4f5"
  license "MIT"
  head "https://github.com/elkirrs/dumper.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "df09a9a9ae3c8adb4ea4e116e174f58d71bdb60c0c5fcf14f84d5f6215400739"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3b4493e806e6c23de034fd338a8766189b97890597a7d757b965f0371ca1f2d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3b4493e806e6c23de034fd338a8766189b97890597a7d757b965f0371ca1f2d9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0196160110e561914cbdeef080333fa7c00884a7ed03c9ea9224f6a8cc40cea8"
    sha256 cellar: :any,                 x86_64_linux:  "0b14438f55185b8db6708944a3cae46ab11855cad265d9dc143f2c8f0f8d18b4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dumper --version")
    cmd = "#{bin}/dumper -config ./notfound.yaml -all=true 2>&1"
    assert_match "configuration loading error", shell_output(cmd, 1)
  end
end
