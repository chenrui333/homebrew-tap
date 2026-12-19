class Tilia < Formula
  desc "Formatter for Haskell source code"
  homepage "https://github.com/mrkkrp/tilia"
  url "https://hackage.haskell.org/package/tilia-0.3.1.0/tilia-0.3.1.0.tar.gz"
  sha256 "a68a024964c557f40354e772b3cd557db6a24bffbceaf370a2c16316d261f51c"
  license "BSD-3-Clause"
  head "https://github.com/mrkkrp/tilia.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e75740867e3fbdc16806e6b5cee773bbbf571ad5b81dd34b3c18bf08615ae5ad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f46646d625bf83ae787ad20ba9a3fd888ba4694d0a07e70c3722c219b83ade8b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4d7c49ab90aa7d6ff78033046b71e1a9e66e5028f0e8eb4ece924d712248c6f4"
    sha256 cellar: :any,                 arm64_linux:   "d2c7860f6d1cf6620a4821c6588c5e83271e2586f74e643d43de8a207267ccab"
    sha256 cellar: :any,                 x86_64_linux:  "847f6871adc30d92854169e3464cbf6f1b860840caade41574dbe31490845305"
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
