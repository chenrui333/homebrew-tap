class Sish < Formula
  desc "HTTP(S)/WS(S)/TCP Tunnels to localhost using only SSH"
  homepage "https://docs.ssi.sh/"
  url "https://github.com/antoniomika/sish/archive/refs/tags/v4.2.0.tar.gz"
  sha256 "9b608ded93308399a0e7bcdb2b6f39eeed531d88b2d890eea60dd12c310ecf0e"
  license "MIT"
  head "https://github.com/antoniomika/sish.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5b2551bfafb402f7425b019d531e7f8f287fc004f1c4c0fc1476628a9512a270"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "674c720b6674c90e7f299224059c41fe85a92b631eabfeeb717232837443b9f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "674c720b6674c90e7f299224059c41fe85a92b631eabfeeb717232837443b9f4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c41249bd2eb8d6fc86d5ded0c26f78dc1ec363e782e72fa7cd25d8eeca288df1"
    sha256 cellar: :any,                 x86_64_linux:  "d326161b87d70d3723872d759ee672c8622b355ae7e06ae335f2e380527eb478"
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
