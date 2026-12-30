class TuiJournal < Formula
  desc "Terminal app for writing and managing journals and notes"
  homepage "https://github.com/AmmarAbouZor/tui-journal"
  url "https://github.com/AmmarAbouZor/tui-journal/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "212cfc1dfa83167f5ff4819c11bb2c17e8f5c2a9b2111b9dfd2d1d071c987fbd"
  license "MIT"
  revision 1
  head "https://github.com/AmmarAbouZor/tui-journal.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d2dc108c44e3312d58db665e757fc3c44c2542c0de293827bac1ae6ce6fc4e5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "74fb44b6d40fbc1f5ea6443ef23aadcc7ae7ae30c0c6b579020beea407bd9207"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2668be192ab6a12da5ce5a2a1027052bd8f188bd946d94d126926e66d3004b50"
    sha256 cellar: :any,                 arm64_linux:   "497d7267a53ce2dc41c89858456e759237a31cbb35be164f76fda449fbc7c18d"
    sha256 cellar: :any,                 x86_64_linux:  "4178dafb3658d255ebbc7ed392b26a60f2841def96b0545936219c953e084e3c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # libgit2-sys 0.18 needs libgit2 1.9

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
    require "utils/linkage"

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

    library = formula_opt_lib("libgit2@1.9")/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"tjournal", library),
           "No linkage with libgit2! Cargo is likely using a vendored version."
  end
end
