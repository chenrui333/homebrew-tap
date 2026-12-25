class BallastCli < Formula
  desc "Load test APIs and compare results against performance snapshots"
  homepage "https://github.com/synoet/ballast"
  # Upstream does not tag releases on GitHub.
  url "https://static.crates.io/crates/ballast/ballast-0.1.2.crate"
  sha256 "5c16f6367c427f68dc56d15c1815d2b35d857b480040ebe7b6d3d68f4543e1ea"
  license "MIT"
  head "https://github.com/synoet/ballast.git", branch: "main"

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
