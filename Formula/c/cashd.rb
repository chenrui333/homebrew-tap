class Cashd < Formula
  desc "TUI for personal finance management"
  homepage "https://github.com/hzqtc/cashd"
  url "https://github.com/hzqtc/cashd/archive/refs/tags/0.3.0.tar.gz"
  sha256 "b077dfdbfe362acbe5aca657b3875fc5d76bdd5bfa383db91a91c45207160796"
  license "MIT"
  head "https://github.com/hzqtc/cashd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8fb1ca84d54262ee9452d8ea99ab094b2ecd9add0954d76c6879a42e2d0e879c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fdcbc1e345143affcfa725b2b35f1d647b24b00875dc055b7aebf51214f2a07a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fdcbc1e345143affcfa725b2b35f1d647b24b00875dc055b7aebf51214f2a07a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0332e1d203550afc9950b768e6c516a8c28aefaa61ebdc071613ef41a62c39c0"
    sha256 cellar: :any,                 x86_64_linux:  "246c0b8624bf29f8f55ace310b66aa669b699fbdf61d946112955104891451df"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The 0.2.0 release embeds an outdated version file.
    (buildpath/".version").atomic_write "#{version}\n" unless build.head?
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cashd --version")
  end
end
