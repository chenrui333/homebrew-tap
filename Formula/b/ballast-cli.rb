class BallastCli < Formula
  desc "Load test APIs and compare results against performance snapshots"
  homepage "https://github.com/synoet/ballast"
  # Upstream does not tag releases on GitHub.
  url "https://static.crates.io/crates/ballast/ballast-0.1.2.crate"
  sha256 "5c16f6367c427f68dc56d15c1815d2b35d857b480040ebe7b6d3d68f4543e1ea"
  license "MIT"
  head "https://github.com/synoet/ballast.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c600c37b23a95c960cf1e642cd99e81c5e5da8e07e4ff1289e132004b25f1b03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e651273dc42f724da19b8d62dc7eacff6440981017e18c836ad298e0312716ba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "761910502a9e2c2e82c7db4fb6363fe0909a1186ad92d7786f21d3c4b3db8869"
    sha256 cellar: :any,                 arm64_linux:   "b6e8ac5cde44aeaf213182fc6c8dd49bc58436c1a1f9554513bc471365e8c931"
    sha256 cellar: :any,                 x86_64_linux:  "52c966ca87ac5ac140236f891832046aa1d1c4006f1bb890603a7f7bf5382221"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@3"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    assert_match "No ballast.json file found", shell_output(bin/"ballast")

    (testpath/"ballast.json").write <<~JSON
      {
        "endpoints": [
          {
            "name": "closed-port",
            "url": "http://127.0.0.1:1/",
            "method": "GET",
            "concurrent_requests": 2,
            "cycles": 3,
            "expected_status": 200,
            "ramp": false
          }
        ]
      }
    JSON
    output = shell_output(bin/"ballast")
    assert_match "FAIL closed-port http://127.0.0.1:1/", output
    assert_match "expected status code 200", output

    test_config = JSON.parse((testpath/".ballast_snapshot.json").read).dig(0, "tests", 0, "config")
    assert_equal 3, test_config["num_cycles"]
    assert_equal 2, test_config["num_concurrent_requests"]
  end
end
