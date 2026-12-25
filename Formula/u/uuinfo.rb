class Uuinfo < Formula
  desc "Debug unique identifiers such as UUID, ULID and Snowflake"
  homepage "https://github.com/Racum/uuinfo"
  url "https://github.com/Racum/uuinfo/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "e00c008e6fc98d4b5aa829a6b7338358f7a577fbfadae78653be4c1772054206"
  license "BSD-3-Clause"
  head "https://github.com/Racum/uuinfo.git", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/uuinfo --version")

    id = "017f22e2-79b0-7cc3-98c4-dc0c0c07398f"
    info = JSON.parse(shell_output("#{bin}/uuinfo --output json --force uuid #{id}"))
    assert_equal "7 (sortable timestamp and random)", info.fetch("version")
    assert_equal "2022-02-22T19:22:22.000Z", info.fetch("datetime")

    output = shell_output("#{bin}/uuinfo --force ulid homebrew", 1)
    assert_match "Invalid ID for this format.", output
  end
end
