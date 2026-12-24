class Tilia < Formula
  desc "Formatter for Haskell source code"
  homepage "https://github.com/mrkkrp/tilia"
  url "https://hackage.haskell.org/package/tilia-0.3.2.0/tilia-0.3.2.0.tar.gz"
  sha256 "51670569eb16c7ee6393a9c3b124f8fca72b6b90ce675e458b42808f5b05148d"
  license "BSD-3-Clause"
  head "https://github.com/mrkkrp/tilia.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "016d51a24e7688fe486ac6ac30c2a7ca096c7fd86fff429bc3fab2b4267c5ea3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "17fa35f88d9c1c75ed87bfbe0950270a0104468692db0792c19194ecb20beffb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "746ca74c9fcf6ac89bc1226c5681e4190487147d0ce3e2206c25c1a0d030bb1f"
    sha256 cellar: :any,                 arm64_linux:   "7730c230afcb0a829acd87404232dffba78aeb3e776127b41897ab50bfde1a4b"
    sha256 cellar: :any,                 x86_64_linux:  "98490b0607726d02ad19de8058efd318273760450520b6e7ef23ac0fcce4945b"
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
