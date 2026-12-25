class Sqly < Formula
  desc "Run SQL against CSV, TSV, LTSV, JSON, Parquet and Excel files"
  homepage "https://nao1215.github.io/sqly/"
  url "https://github.com/nao1215/sqly/archive/refs/tags/v1.8.3.tar.gz"
  sha256 "6ced92b0777ed6f1057b745238d4534c1659b95e1e1e4b26c0a209a1dafdcc1d"
  license "MIT"
  head "https://github.com/nao1215/sqly.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/nao1215/sqly/config.Version=v#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sqly --version")

    (testpath/"users.csv").write <<~CSV
      id,name
      1,alice
      2,bob
    CSV
    (testpath/"orders.tsv").write "user_id\titem\n1\tbook\n1\tpen\n"

    query = "SELECT name, COUNT(*) AS n FROM users JOIN orders ON id = user_id GROUP BY name"
    output = shell_output("#{bin}/sqly --output-format csv --sql '#{query}' users.csv orders.tsv")
    assert_equal "name,n\nalice,2\n", output

    output = shell_output("#{bin}/sqly --output-format invalid users.csv 2>&1", 2)
    assert_match 'invalid output format "invalid"', output
  end
end
