class Beelzebub < Formula
  desc "Secure low code honeypot framework, leveraging AI for System Virtualization"
  homepage "https://beelzebub-honeypot.com/"
  url "https://github.com/mariocandela/beelzebub/archive/refs/tags/v3.10.2.tar.gz"
  sha256 "948c9cea2fc4416cdf3fb30e3f85313b8c564785d05bacede44bbf21270d0d05"
  license "GPL-3.0-only"
  head "https://github.com/mariocandela/beelzebub.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "82884d7a3f4fe901894eea5531dae83268a1a0463a0fb62db36fe995ae09ef70"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ec6958abd667cfb38415b6f96cb50e09e4119c9a31a57012cb47843f14fd291d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3d5b7c1d84b1b126aa4bd0058103fdfa2673291cadfb60fb4c1a796d5b32780a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a0cbc5e6ff7c1a8917aa2890e5506e7a71bab552a3851a99d271fc95958fcd4d"
    sha256 cellar: :any,                 x86_64_linux:  "d8dfc54e6fd11e7a728da5d990f34cbdfe5df450bbd8caec36c2adc9d26955be"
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
