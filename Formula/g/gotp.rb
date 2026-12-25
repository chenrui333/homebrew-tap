class Gotp < Formula
  desc "Manage and generate time-based one-time passwords"
  homepage "https://sr.ht/~shulhan/gotp/"
  url "https://git.sr.ht/~shulhan/gotp/archive/v0.7.0.tar.gz"
  sha256 "d47cb3404934fa1b1b0116dcf1cf7cab9d8039bf0e391330fd391d8181a25508"
  license "GPL-3.0-only"
  head "https://git.sr.ht/~shulhan/gotp", branch: "main"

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
