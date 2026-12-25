class Grafatui < Formula
  desc "TUI for exploring Prometheus metrics and Grafana dashboards"
  homepage "https://fedexist.github.io/grafatui/"
  url "https://github.com/fedexist/grafatui/archive/refs/tags/v0.1.20.tar.gz"
  sha256 "6d485f1259bcd74ab3cd50e568b6e382b9af53542e35b191b742e1934c03a93d"
  license "Apache-2.0"
  head "https://github.com/fedexist/grafatui.git", branch: "main"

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
