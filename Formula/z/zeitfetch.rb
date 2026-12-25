class Zeitfetch < Formula
  desc "Instantaneous snapshots of system information"
  homepage "https://github.com/nidnogg/zeitfetch"
  url "https://github.com/nidnogg/zeitfetch/archive/refs/tags/v0.1.16.tar.gz"
  sha256 "dfdfb0eb37b8b305b3964338a72b6171aa6bea6a2269170ddeefbec465e418c0"
  license "MIT"
  head "https://github.com/nidnogg/zeitfetch.git", branch: "main"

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
