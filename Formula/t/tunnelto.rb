class Tunnelto < Formula
  desc "Expose your local web server to the internet with a public URL"
  homepage "https://github.com/agrinman/tunnelto"
  # Upstream removed its GitHub tags and the client source; releases are published on crates.io.
  url "https://static.crates.io/crates/tunnelto/tunnelto-0.2.1.crate"
  sha256 "01700d10b2f77011535a53fba4628fd815aff77287f42e99f02fbb1aa10991ca"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9a01859f688dc51c6f01dcb782c54164c2de26765ad860ed7d9637d4280842e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "15ac13136d580b12fca01ed0494b4ca32c37b2cab255036ef506ba3b72374dde"
    sha256 cellar: :any,                 arm64_linux:   "7fc12dd35fba83deb08bc9d8462e7f62d4971a98813f63f6c942f945558bc8bf"
    sha256 cellar: :any,                 x86_64_linux:  "db16f38e804b535d9039021ce2782589d8166c40963e1f2da912e6991d841b84"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tunn --version")

    output = shell_output("#{bin}/tunnelto set-auth --key brew-test-key 2>&1")
    assert_match "Authentication key stored successfully!", output
    assert_equal "brew-test-key", (testpath/".tunnelto/key.token").read
  end
end
