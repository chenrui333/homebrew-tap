class Tilia < Formula
  desc "Formatter for Haskell source code"
  homepage "https://github.com/mrkkrp/tilia"
  url "https://hackage.haskell.org/package/tilia-0.3.0.0/tilia-0.3.0.0.tar.gz"
  sha256 "30d67e81fa6ed329d62b2909b5df6773b76a8abe0e291686de7f2c3fc819cdff"
  license "BSD-3-Clause"
  head "https://github.com/mrkkrp/tilia.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a0fafe9b8b6f7fd7b477afecbf8e64a38bbbdd1e6ee81f19969e106075100482"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "15b8ded7bc1c7632b1ac81699c56add71ec9830bee8621ebb8a71fdbaa04b00d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d8a5f0535a6b68e0281bfa6ec087647cb1aef9b598154a7c198497ebd81cce45"
    sha256 cellar: :any,                 arm64_linux:   "57bf49e97e03203003ed17e025ca303c98767ea026dfc073b1c6d7badedf307b"
    sha256 cellar: :any,                 x86_64_linux:  "38d01cd5a564a20141fa8ddd6eddafa9a6b8cc99128eee2671ca42d6f83813ad"
  end

  # Tilia consults Cabal build plans and GHC's package database at runtime.
  depends_on "cabal-install"
  depends_on "ghc"
  depends_on "gmp"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tilia --version")

    (testpath/"cabal.project").write("packages: .\nactive-repositories: none\n")
    (testpath/"test.cabal").write <<~CABAL
      cabal-version: 2.4
      name: test
      version: 0.1.0.0
      build-type: Simple

      library
        exposed-modules: Example
        hs-source-dirs: src
        default-language: Haskell2010
        build-depends: base >=4.14 && <5
    CABAL
    (testpath/"src").mkpath
    source = testpath/"src/Example.hs"
    source.write("module Example where\nvalue=1\n")

    system bin/"tilia", "inplace", "lib:test"
    assert_equal "module Example where\n\nvalue = 1\n", source.read
  end
end
