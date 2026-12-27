class Nless < Formula
  desc "Excel for your logs — pipe in anything, wrangle it into columns"
  homepage "https://github.com/mpryor/nothing-less"
  url "https://github.com/mpryor/nothing-less/archive/refs/tags/2.2.0.tar.gz"
  sha256 "052d28e0fa5c7fc7c6164b5801e5498f047881a06fb3c246dab805485a52d014"
  license "MIT"
  head "https://github.com/mpryor/nothing-less.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    sha256 cellar: :any_skip_relocation, all: "522c560c2707a39cdefdb57dbd1c6d0eac06665f5e0a6a068d074581e22033a0"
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
