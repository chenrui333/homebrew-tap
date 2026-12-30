class Beelzebub < Formula
  desc "Secure low code honeypot framework, leveraging AI for System Virtualization"
  homepage "https://beelzebub-honeypot.com/"
  url "https://github.com/beelzebub-labs/beelzebub/archive/refs/tags/v3.10.4.tar.gz"
  sha256 "9301375acbe6470012355c21cd4d666926a5685e759dff81ea030b710d25d8fc"
  license "GPL-3.0-only"
  head "https://github.com/beelzebub-labs/beelzebub.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "80428c7efc266084fa4e3336a1082c7ea69e2b148bf6d7835c31806c6271f283"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8f374bf693c74dd5dad23d9724e39edc9e17adf316c585cf8009c29dc6ea2bd6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8f3a193a6ab2343a67074708aaee448c73cf2415ea48ddda3b813f3c98468ba2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f5e141cde4837d875555eb33650cec34d78a93b1e6f5f2c8a4eacf0dfec3e0d6"
    sha256 cellar: :any,                 x86_64_linux:  "9d0d74844629c0b8942b3d0f7f3e87d55c7a629d4f80b5bf6ada1141e60ef2eb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    output = shell_output("#{bin}/beelzebub validate 2>&1")
    assert_match "0 errors, 0 warnings", output
  end
end
