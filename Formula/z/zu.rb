class Zu < Formula
  desc "Minimalist key-value DB with disk persistence and in-memory cache"
  homepage "https://github.com/539hex/zu"
  url "https://github.com/539hex/zu/archive/refs/tags/v0.5.1-alpha.tar.gz"
  sha256 "1bf8d4e8a5642f1d46b3ba3ddfde2c910316b6159edc4757b0dc8b98222fe0e0"
  license "BSD-2-Clause"

  # Upstream publishes only prereleases so far.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-alpha)?)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f22a91179a8c40825ccb8750b9a4f542c521f130da3e2fe1be48a887cb81e9f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "33cf50c7d732983762924496548c40d177655f5bd349ccf2f1b115c156466414"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3c587ae69c575f287d0d0fc99dd30b185f2a8bb9366a8b1a0043917bb1f08d47"
    sha256 cellar: :any,                 arm64_linux:   "b84495cf8e046926fa1e8d525dad9c05fbee359a3f2b46f74021f936e3650ed6"
    sha256 cellar: :any,                 x86_64_linux:  "1672243d6e369c41dc4a277d6977dd5977d7ec780fe95706d0160e384843c77a"
  end

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "readline"
  end

  # zu always starts its in-house REST server on a local TCP port at startup.
  allow_network_access! :test

  def install
    system "make", "CC=#{ENV.cc}", "CFLAGS=#{ENV.cflags}"
    bin.install "zu"
  end

  test do
    output = pipe_output(bin/"zu", "help\nexit\n", 0)
    assert_match "Starting in-house REST server on port 1337", output
  end
end
