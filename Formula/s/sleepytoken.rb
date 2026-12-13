class Sleepytoken < Formula
  desc "Schedule overnight tasks for AI coding agents"
  homepage "https://github.com/erkamyaman/sleepytoken"
  url "https://github.com/erkamyaman/sleepytoken/archive/refs/tags/v1.0.4.tar.gz"
  sha256 "40e7d894f898202a9d5b17a0b7989c7339f063ebf58450450489a12e28cafb7e"
  license "MIT"
  head "https://github.com/erkamyaman/sleepytoken.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "58bc00d8f1f04144ad0dd8f58ba6e69edf79f3b5333237a9506e22f14ef803aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "dc545baaa69764f391218daae1edc4a6e225b931241ac4ee83eb411c2af87f03"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3ee94c07ed0979a677eca31424dcc887229792b4b783c0b2acb826d46e9fec1f"
    sha256 cellar: :any,                 arm64_linux:   "1e883d58ded1589cfae398531e4298f577842939cac3106aa3ad7d8eb2b8de10"
    sha256 cellar: :any,                 x86_64_linux:  "9beb0162d265f7147c505f0bc7fbf98f95e62059e32e68d3bc8404a55340f50c"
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
    assert_match version.to_s, shell_output("#{bin}/sleepytoken --version")

    ENV["SLEEPYTOKEN_HOME"] = testpath
    system bin/"sleepytoken", "pin", "Review the changelog"
    assert_equal "- Review the changelog\n", (testpath/"queue.md").read
  end
end
