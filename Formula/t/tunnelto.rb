class Tunnelto < Formula
  desc "Expose your local web server to the internet with a public URL"
  homepage "https://github.com/agrinman/tunnelto"
  # Upstream removed its GitHub tags and the client source; releases are published on crates.io.
  url "https://static.crates.io/crates/tunnelto/tunnelto-0.2.1.crate"
  sha256 "01700d10b2f77011535a53fba4628fd815aff77287f42e99f02fbb1aa10991ca"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "09dfcd41b2a9f1a76ddbc7a8411532ecb06b88601c23a6db871239b9e63b8b20"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "36c96875969b4428245b8799ca44316cf7429332106d2d9575a090b0344c337f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "00b55f265157998c44ca50d5c4943bf46adcb7419470e455f9dfa671beb157f5"
    sha256 cellar: :any,                 arm64_linux:   "97bea0532bfabaed0f299543f40d641f0820ff7e4290ca17bb1f8f9e73ac2dbf"
    sha256 cellar: :any,                 x86_64_linux:  "9ac0543969a277aa0432a40989f9a3bd7e2ae27ff5c4535a5567543385ff02f2"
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
