class Texo < Formula
  desc "Terminal workspace for LaTeX resumes with PDF preview"
  homepage "https://github.com/hexaquarks/texo"
  url "https://github.com/hexaquarks/texo/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "05141c20d4e6ac8dca469d71f2ee4b0bb3a2fffd78dcbde15776b3d7102e5349"
  license "MIT"
  head "https://github.com/hexaquarks/texo.git", branch: "main"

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
