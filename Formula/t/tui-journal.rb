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
    manifest_sha256 "0f2c27d9e6f8d1d0226ec4db87cc9adb4d8d8e9dff7b0d9b953bebd7d1cf49ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fc3d201bc423ba074fc921d5dfde1228fe4076d6b8531d40e64e901edfea4ebb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1f3165189ccc4e74fd29f7bc20709bd16d9e497c400c5e51f88f209cc84b0246"
    sha256 cellar: :any,                 arm64_linux:   "693f4b513b55374ab569666c3ba03be225530660970ce15d477ee98431369c96"
    sha256 cellar: :any,                 x86_64_linux:  "63ac07d4371e5c3a774bc7812e8f0c813286f5f3866095531ff9e136d190d0cc"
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
