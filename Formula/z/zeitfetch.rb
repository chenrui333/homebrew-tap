class Zeitfetch < Formula
  desc "Instantaneous snapshots of system information"
  homepage "https://github.com/nidnogg/zeitfetch"
  url "https://github.com/nidnogg/zeitfetch/archive/refs/tags/v0.1.16.tar.gz"
  sha256 "dfdfb0eb37b8b305b3964338a72b6171aa6bea6a2269170ddeefbec465e418c0"
  license "MIT"
  head "https://github.com/nidnogg/zeitfetch.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "675ffcf223099f5542d0d17f66cdfc05d180fe928fe8634b02079ba040f75a4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d9869e0290c28c34bd15453f9b98fe42a684523141998ab946e8c3f202cf83ab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e1846360e94c90e617b6b3ad8de599ba5fdf9ec789df3e7e9dccfd853613e9ff"
    sha256 cellar: :any,                 arm64_linux:   "ccac478c0649d71029c61fadf1758d58545e78b8112d42cf95ea6d0a1017c475"
    sha256 cellar: :any,                 x86_64_linux:  "3840504eb554c7232445fd8ebe479d4c0ed1c78c30aaf5592e7e14f4e6b147bd"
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
    assert_match version.to_s, shell_output("#{bin}/zeitfetch --version")

    kernel = shell_output("uname -r").chomp
    assert_match "Kernel\e[0m: #{kernel}", shell_output("#{bin}/zeitfetch --no-logo")

    output = shell_output("#{bin}/zeitfetch --no-logo --logo-only", 1)
    assert_match "Please include only one of the following arguments", output
  end
end
