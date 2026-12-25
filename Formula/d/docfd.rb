class Docfd < Formula
  desc "TUI multiline fuzzy document finder"
  homepage "https://darrenldl.github.io/docfd/"
  url "https://github.com/darrenldl/docfd/archive/refs/tags/13.3.0.tar.gz"
  sha256 "aad460f091874530017a5e5876ac6b42f38c9ff731065109a73ffbe2019fdc30"
  license "MIT"
  head "https://github.com/darrenldl/docfd.git", branch: "main"

  depends_on "ocaml" => :build
  depends_on "opam" => :build
  depends_on "pkgconf" => :build

  uses_from_macos "unzip" => :build
  uses_from_macos "sqlite"

  deny_network_access!

  def fetch
    system "opam", "init", "--compiler=ocaml-system", "--disable-sandboxing", "--no-setup"
    # TODO: Remove this pin once opam ships a Dune with https://github.com/ocaml/dune/pull/16597,
    # because Dune 3.25.0 fails when the sandbox blocks its RPC socket.
    system "opam", "pin", "add", "--no-action", "dune", "3.24.2"
    system "opam", "install", ".", "--deps-only", "--download-only"
  end

  def install
    # TODO: Remove once opam ships a `re` newer than 1.14.0. Its benchmarks/dune only accepts `true` or `false`
    # in this variable, so the build fails when it is `1`: https://github.com/ocaml/ocaml-re/tree/1.14.0/benchmarks
    ENV.delete "CI"

    system "opam", "install", ".", "--deps-only"
    system "opam", "exec", "--", "dune", "build", "--release", "bin/docfd.exe"
    bin.install "_build/default/bin/docfd.exe" => "docfd"
  end

  def caveats
    <<~EOS
      PDF files need `pdftotext` (brew install poppler), and EPUB, ODT, DOCX and HTML files need pandoc:
        brew install pandoc
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/docfd --version")

    # Docfd refuses to start without an editor, even when it only prints results.
    ENV["EDITOR"] = "true"
    (testpath/"docs/ale.txt").write "malted barley and hops\n"
    (testpath/"docs/cider.txt").write "pressed apple juice\n"
    args = "--cache-dir #{testpath}/cache --no-pdftotext --no-pandoc -l docs"
    output = shell_output("#{bin}/docfd --search 'barley hops' #{args}")
    assert_match "ale.txt", output
    refute_match "cider.txt", output
    shell_output("#{bin}/docfd --search \"'homebrew\" #{args}", 1)
  end
end
