class Grafatui < Formula
  desc "TUI for exploring Prometheus metrics and Grafana dashboards"
  homepage "https://fedexist.github.io/grafatui/"
  url "https://github.com/fedexist/grafatui/archive/refs/tags/v0.1.20.tar.gz"
  sha256 "6d485f1259bcd74ab3cd50e568b6e382b9af53542e35b191b742e1934c03a93d"
  license "Apache-2.0"
  head "https://github.com/fedexist/grafatui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "865e758e97aa819fc9ee1f937e6a11f26a21b45dee07842d3a101a262f3a5dbf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a91b78cd56430e10d3ad70f805250a5bcdb38fdad98616b04af671a7b45729b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c7a0ab14694b9cda2180cd7a780b079fe175f2edd046abfa1810f71542dd4d36"
    sha256 cellar: :any,                 arm64_linux:   "71944b0900ac090be510caef4f8905569274bec6972e8b7a9226f0741854298e"
    sha256 cellar: :any,                 x86_64_linux:  "b14273109c13ae90743fd6dba1c26bd8dc886676f005e2be6111ce04848235fb"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"grafatui", "completions")
    (man1/"grafatui.1").write Utils.safe_popen_read(bin/"grafatui", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/grafatui --version")

    (testpath/"dashboard.json").write <<~JSON
      {
        "title": "Homebrew",
        "panels": [
          {
            "type": "graph",
            "title": "Targets",
            "gridPos": { "x": 0, "y": 0, "w": 12, "h": 8 },
            "targets": [{ "expr": "up{job=\\"${missing}\\"}", "legendFormat": "{{instance}}" }]
          }
        ]
      }
    JSON
    validate = "#{bin}/grafatui --validate --grafana-json dashboard.json"
    summary = JSON.parse(shell_output("#{validate} --format json"))
    assert_equal "Homebrew", summary.fetch("title")
    assert_equal 1, summary.fetch("panel_count")

    output = shell_output("#{validate} --strict 2>&1", 1)
    assert_match "unresolved variable `${missing}`", output
    assert_match "validation failed with", output
  end
end
