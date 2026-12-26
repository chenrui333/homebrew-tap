class Docfd < Formula
  desc "TUI multiline fuzzy document finder"
  homepage "https://darrenldl.github.io/docfd/"
  url "https://github.com/darrenldl/docfd/archive/refs/tags/13.3.0.tar.gz"
  sha256 "aad460f091874530017a5e5876ac6b42f38c9ff731065109a73ffbe2019fdc30"
  license "MIT"
  head "https://github.com/darrenldl/docfd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bc530a3962e179ed99ff91ef1495c17fc5135551ade5aaa01b62475c28eab75e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bac1d46bfc6eca4976cd342e67194bca3c490b84bf97fbfa7bd9b6149f0d39ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a8a30d89fca3c96dbcc4e1b22cce26e918df76bf768c8ad3a62076b3bd43b6de"
    sha256                               arm64_linux:   "ad5450ad8cf286b92338e185ba9ea2376ec82e969d5e9d1c518e7ea22cecb1ed"
    sha256                               x86_64_linux:  "8a996266e690b6077bbf9e23b311fe03302a2aafef99eba81fcfde9e84e9716c"
  end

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
