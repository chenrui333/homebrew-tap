class Sqly < Formula
  desc "Run SQL against CSV, TSV, LTSV, JSON, Parquet and Excel files"
  homepage "https://nao1215.github.io/sqly/"
  url "https://github.com/nao1215/sqly/archive/refs/tags/v1.8.3.tar.gz"
  sha256 "6ced92b0777ed6f1057b745238d4534c1659b95e1e1e4b26c0a209a1dafdcc1d"
  license "MIT"
  head "https://github.com/nao1215/sqly.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "85f5c975bdf44bbeae1e424c8b7a3867f28430f6f224d7a41e8e522e19d2ee5a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e4d18671bebb853ba1caf51c094b6b2a01a59413e50a5427b7bd2e5b5a393bcf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e4d18671bebb853ba1caf51c094b6b2a01a59413e50a5427b7bd2e5b5a393bcf"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "97494ef3a87d7597aa54d44c7eebfc742225fb62f3d5f089965feaf39b768dbd"
    sha256 cellar: :any,                 x86_64_linux:  "7c86cdf0611ae5488ab0ad83de01a1f876687d7afb2144d5aba44f685f3723f1"
  end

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
