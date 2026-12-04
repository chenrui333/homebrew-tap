class Grmon < Formula
  desc "Command-line monitoring for goroutines"
  homepage "https://github.com/bcicen/grmon"
  url "https://github.com/bcicen/grmon/archive/refs/tags/v0.1.tar.gz"
  sha256 "5a01e42a168e822e96ab08848a8c6b2db990ed41d5581fd98759b6fd98dfc364"
  license "MIT"
  revision 1
  head "https://github.com/bcicen/grmon.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d48dc54277be445e4324d67836e07bdfb431047ca33a27f1fba11b709f5d8554"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b7e7334d58e6e3db1396fc9a92af48135928135e3c035130a42a35e6739b309b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b7e7334d58e6e3db1396fc9a92af48135928135e3c035130a42a35e6739b309b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "fa035105ac1193c13b058e78f0065ea4af1a5d32a8006286c527c57f5307c7bc"
    sha256 cellar: :any,                 x86_64_linux:  "892560ad48014e6ddb0480e671bdcbb4f9dc4f43706bd049a385bab0f5e8e34f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    # Upstream does not expose a version command.
    output = shell_output("#{bin}/grmon -i invalid 2>&1", 2)
    assert_match 'invalid value "invalid" for flag -i', output
  end
end
