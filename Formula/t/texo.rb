class Texo < Formula
  desc "Terminal workspace for LaTeX resumes with PDF preview"
  homepage "https://github.com/hexaquarks/texo"
  url "https://github.com/hexaquarks/texo/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "05141c20d4e6ac8dca469d71f2ee4b0bb3a2fffd78dcbde15776b3d7102e5349"
  license "MIT"
  head "https://github.com/hexaquarks/texo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e3c010fc02da9b7b0d8076c64d2e381450b6d949787b7fbb7c1e6dcd5633fb0d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e91a5ec84c151503458467f83026038a45c08384bec07deb1280f5869692958f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0ffb3c80f984660cdb60743d81f5f9a2d24b8cd6c026042b8ce0bb96466a3a37"
    sha256 cellar: :any,                 arm64_linux:   "310df2f29b0d9d4b0a1f3d8ef1732efae7e488a149dc134809c0930cfa2cca62"
    sha256 cellar: :any,                 x86_64_linux:  "72b34b5e04e6e5cb62d4dc87c4d9e4602312f2d8a66f33eb183492a76ccdb167"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "poppler"
  depends_on "tectonic"

  on_linux do
    depends_on "bubblewrap"
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    if OS.linux?
      # Mount Homebrew's prefix in the compile sandbox so Tectonic finds its libraries.
      inreplace "src/sandbox.rs", "\"/nix/store\",\n    ] {",
                                  "\"/nix/store\",\n        \"#{HOMEBREW_PREFIX}\",\n    ] {"
    end

    system "cargo", "install", *std_cargo_args
    pkgshare.install "tests/fixtures/import-single-column.pdf"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/texo --version")

    # This is the worker the TUI runs to import a PDF resume.
    output = shell_output("#{bin}/texo --convert-import-pdf #{pkgshare}/import-single-column.pdf")
    assert output.start_with?("\\documentclass{article}")
    assert_match "research \\& reporting", output

    (testpath/"invalid.pdf").write "%PDF-1.7\ninvalid data"
    output = shell_output("#{bin}/texo --convert-import-pdf invalid.pdf 2>&1", 1)
    assert_match "Could not read PDF", output
  end
end
