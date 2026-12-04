class Sish < Formula
  desc "HTTP(S)/WS(S)/TCP Tunnels to localhost using only SSH"
  homepage "https://docs.ssi.sh/"
  url "https://github.com/antoniomika/sish/archive/refs/tags/v4.1.2.tar.gz"
  sha256 "c9460e8a1ba3b064a896eebee3f29cac693fe4c8c855da6d9f8c06729c50090d"
  license "MIT"
  head "https://github.com/antoniomika/sish.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3467e4def677a04912ddd5533aff8e3d6c918b471d6962db3882a953da45b8d0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "feeb488e4669acee0b975ce508776f1a93893d6558674fa7eddd491eddfedfdb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "feeb488e4669acee0b975ce508776f1a93893d6558674fa7eddd491eddfedfdb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d05f4145c850135c46fbd84c10d262d242e2b4c929b8bfae0bbbd21f763572c0"
    sha256 cellar: :any,                 x86_64_linux:  "63050d6098043965520c0969869263bc32f2b25e33ee2038d05c173d53a1726e"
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
