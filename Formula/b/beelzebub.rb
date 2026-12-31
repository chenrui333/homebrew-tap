class Beelzebub < Formula
  desc "Secure low code honeypot framework, leveraging AI for System Virtualization"
  homepage "https://beelzebub-honeypot.com/"
  url "https://github.com/beelzebub-labs/beelzebub/archive/refs/tags/v3.10.4.tar.gz"
  sha256 "9301375acbe6470012355c21cd4d666926a5685e759dff81ea030b710d25d8fc"
  license "GPL-3.0-only"
  head "https://github.com/beelzebub-labs/beelzebub.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9fc9569ac45ecdf4675e214f0d7dad745c4c5d2d5ea6d14e38af5d8d38beea06"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c7edec19276be1a947416745a744c2396d4333fe2b2ef64383595e7abc7dd633"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "385d55a6d88fe27906b709265ba02e22b808610a8bc502930a6ee2a4b0b3b92b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "025b21b0374fa56d17d5caa2cde157c42b9ebff2c876b1999b8766efb755d660"
    sha256 cellar: :any,                 x86_64_linux:  "92928bb2be2ab5c6339a309778f31027398c2798ca3b523d5056377c2c5fd332"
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
