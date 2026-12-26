class Gotp < Formula
  desc "Manage and generate time-based one-time passwords"
  homepage "https://sr.ht/~shulhan/gotp/"
  url "https://git.sr.ht/~shulhan/gotp/archive/v0.7.0.tar.gz"
  sha256 "d47cb3404934fa1b1b0116dcf1cf7cab9d8039bf0e391330fd391d8181a25508"
  license "GPL-3.0-only"
  head "https://git.sr.ht/~shulhan/gotp", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d1a031a157b3bb773a95cc329640a6ccc58e3b5c8015c33c34101354ce8c298c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c6a8ea7203615308d262f7172827bb509db53dc2ee19b35c89b2f7d2aec9bf80"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c6a8ea7203615308d262f7172827bb509db53dc2ee19b35c89b2f7d2aec9bf80"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2fd6c59e9cb423f07ab8322a677fc6bea224c21f41e0931bd4e6f3699ac2e522"
    sha256 cellar: :any,                 x86_64_linux:  "d0563e1b405392c813a7de2b1d78d98598d0dc84c04dc4a2c0bd9ca2a6cbf332"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X kilabit.info/gotp.Version=#{version}"), "./cmd/gotp"
    bash_completion.install "_sys/usr/share/bash-completion/completions/gotp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gotp version")

    # The huge time step keeps the counter at 0, whose code is listed in RFC 4226, appendix D.
    system bin/"gotp", "add", "brew", "SHA1:GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ:6:100000000000"
    assert_equal "755224", shell_output("#{bin}/gotp gen brew").strip
  end
end
