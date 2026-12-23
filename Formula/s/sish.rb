class Sish < Formula
  desc "HTTP(S)/WS(S)/TCP Tunnels to localhost using only SSH"
  homepage "https://docs.ssi.sh/"
  url "https://github.com/antoniomika/sish/archive/refs/tags/v4.2.1.tar.gz"
  sha256 "618822ee89e3bc107a251994f8ccfb6038805155fac4463459a4515b2b734ced"
  license "MIT"
  head "https://github.com/antoniomika/sish.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "79a1c93dfc3ea6bda0bee91b51d62fc7e9a839a5e1df5d72225cc7d447916a86"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "11c078deb2e3e96004801b3f22ee016acbe8eaca5b8a71f34757399163573bff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "11c078deb2e3e96004801b3f22ee016acbe8eaca5b8a71f34757399163573bff"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ba1de585791559ba22637f7da02d1914eba64517d982dfa328f69f2848c4b6d4"
    sha256 cellar: :any,                 x86_64_linux:  "3850cc1d2c34cab71489a6720f6a18611242b8699c81feaf36453b97cc6f7dce"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/antoniomika/sish/cmd.Version=#{version}
      -X github.com/antoniomika/sish/cmd.Commit=#{tap.user}
    ]

    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sish --version")

    # Listener addresses are validated before any SSH/HTTP listener is opened
    assert_match "notaport", shell_output("#{bin}/sish --ssh-address=localhost:notaport 2>&1", 1)
  end
end
