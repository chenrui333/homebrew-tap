class TuiJournal < Formula
  desc "Terminal app for writing and managing journals and notes"
  homepage "https://github.com/AmmarAbouZor/tui-journal"
  url "https://github.com/AmmarAbouZor/tui-journal/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "212cfc1dfa83167f5ff4819c11bb2c17e8f5c2a9b2111b9dfd2d1d071c987fbd"
  license "MIT"
  head "https://github.com/AmmarAbouZor/tui-journal.git", branch: "main"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tjournal --version")

    (testpath/"config/config.toml").write <<~TOML
      backend_type = "Json"
      scroll_per_page = 7

      [json_backend]
      file_path = "#{testpath}/entries.json"
    TOML
    output = shell_output("#{bin}/tjournal --config #{testpath}/config print-config")
    assert_match 'backend_type = "Json"', output
    assert_match "scroll_per_page = 7", output
    assert_match "file_path = \"#{testpath}/entries.json\"", output
    assert_match "history_limit = 10", output
  end
end
