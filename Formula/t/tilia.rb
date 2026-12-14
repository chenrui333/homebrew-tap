class Tilia < Formula
  desc "Formatter for Haskell source code"
  homepage "https://github.com/mrkkrp/tilia"
  url "https://hackage.haskell.org/package/tilia-0.3.0.0/tilia-0.3.0.0.tar.gz"
  sha256 "30d67e81fa6ed329d62b2909b5df6773b76a8abe0e291686de7f2c3fc819cdff"
  license "BSD-3-Clause"
  head "https://github.com/mrkkrp/tilia.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "25f60b0c427777aa175828c830f03bbcfa93c96558a98ddb864199eb4ffa989f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0a435e1fd13e946627d985ca31e24ee5b872065990bf7706fe7e49b6df7de79a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6b526c92149528cf70484af0f8d4c55c8dafba1b5caeda1e2321a222b95767bc"
    sha256 cellar: :any,                 arm64_linux:   "26a459cb60aaae879099332d59783e446f3776aee0e6c49b9454ec0cc184079c"
    sha256 cellar: :any,                 x86_64_linux:  "795e693be8ffabd0c8cea1bb089fcff47679b0b84b440f6b15d170e0e3032dd4"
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
