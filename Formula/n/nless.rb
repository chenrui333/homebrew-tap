class Nless < Formula
  desc "Excel for your logs — pipe in anything, wrangle it into columns"
  homepage "https://github.com/mpryor/nothing-less"
  url "https://github.com/mpryor/nothing-less/archive/refs/tags/2.2.0.tar.gz"
  sha256 "052d28e0fa5c7fc7c6164b5801e5498f047881a06fb3c246dab805485a52d014"
  license "MIT"
  head "https://github.com/mpryor/nothing-less.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d077e762fd4a3fb9806a193d9fdeb87c5ff0b7076d0b4f6ba471d5903044128e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a4a8e102418d6dcdbe2aafab5fcde492ac1869918032a824ec6bbf197c3d6a75"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "904ef565caa723645afd1b1c7bd2ab22f5c79d56eeb18d3691711027d66565cd"
    sha256 cellar: :any,                 arm64_linux:   "ea114e28c5c1a81cf1e46f263fbf774194c563be1fc7565f46414e25b33fcd1a"
    sha256 cellar: :any,                 x86_64_linux:  "a5aa6f108e6ffe3d340dc4d64e605a906e50672e9811eb6439b5420915b1ba00"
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
    assert_match version.to_s, shell_output("#{bin}/nless --version 2>&1")

    (testpath/"orders.csv").write <<~CSV
      item,status,date
      early,shipped,2026-01-02
      ignored,pending,2026-06-01
      late,shipped,2026-05-01
    CSV
    output = shell_output("#{bin}/nless --no-tui -d , -f 'status=^shipped$' " \
                          "-s date=desc -o json #{testpath}/orders.csv")
    rows = output.lines.map { |line| JSON.parse(line) }
    assert_equal %w[late early], rows.map { |row| row.fetch("item") }
  end
end
