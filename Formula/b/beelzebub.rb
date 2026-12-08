class Beelzebub < Formula
  desc "Secure low code honeypot framework, leveraging AI for System Virtualization"
  homepage "https://beelzebub-honeypot.com/"
  url "https://github.com/mariocandela/beelzebub/archive/refs/tags/v3.10.1.tar.gz"
  sha256 "a7e7680385b91c70262e6e61a0c39311ceeb87472c8059541d9b2b12a4681341"
  license "GPL-3.0-only"
  head "https://github.com/mariocandela/beelzebub.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1cf1abadff835c26d17a374fb9d29712523b3b38451f452399f0a2057c039d4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d293ec221dde383148f6270832166a59a7cd86c1a50f1ec7f689968ed3521c68"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "728d19ffd248d19597889b54ea3465317576f7006b47132220f6de6ee6216f4b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "26da8c082c46d3e3071a858f894f546b623e16d4a86c24e04bb0812127a423fe"
    sha256 cellar: :any,                 x86_64_linux:  "bb411c1be889022e276cba84a38c8af0b81fa722015b69e901b920c35578426e"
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
