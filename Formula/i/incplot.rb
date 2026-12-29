class Incplot < Formula
  desc "Draw Unicode plots in the terminal from JSON, CSV and TSV data"
  homepage "https://github.com/InCom-0/incplot"
  url "https://github.com/InCom-0/incplot/archive/refs/tags/v1.0.4.tar.gz"
  sha256 "50708caae1f10e873197f45c13df3c06b059052ddd6c391a73c2a0ea29e4a493"
  license "MIT"

  # Upstream also tags dated snapshots.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "36f5f4d07ffa1ec9a9d59111d303c4caf455735237a027f9f904d9706bbc4232"
    sha256 arm64_tahoe:   "afc31f2c7ac0d4dbd954a3794d5a667166b2bf2f9b84e5700928bbab4c2a2497"
    sha256 arm64_sequoia: "30174fc9f0c341ef8da064c3029a087dd1a2829c7cc2ef7994ed56e15e2a47df"
    sha256 arm64_linux:   "f5f299b2aa2f63a75dfef5f1101884a94073a9f8f2f6288227dd8c8a1a82627c"
    sha256 x86_64_linux:  "5cd4bb1bf67d7dae48b200e88f5fab15ecc2e40a33f106b88c4263dd719a5876"
  end

  depends_on "argparse" => :build
  depends_on "cmake" => :build
  depends_on "indicators" => :build
  depends_on "magic_enum" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pkgconf" => :build
  depends_on "cpr"
  depends_on "fontconfig"
  depends_on "harfbuzz"
  depends_on "libarchive"
  depends_on "woff2"
  depends_on "xxhash"

  uses_from_macos "curl"
  uses_from_macos "sqlite"

  on_linux do
    depends_on "gcc"
    depends_on "zlib-ng-compat"

    fails_with :gcc do
      version "14"
      cause "Requires the C++23 <mdspan> header"
    end
  end

  # Upstream tracks the branches of these projects, so they are pinned to the
  # commits that were current when the release was tagged. Only incstd is older, with the unordered_dense
  # version it asks for: newer commits need `std::views::pairwise`, which Apple's C++ library lacks.
  resource "incerr" do
    url "https://github.com/InCom-0/incerr/archive/2c09c733bdb43d18f89337b4d47e88fab85a08e2.tar.gz"
    version "20260325"
    sha256 "daafa1bd85dcd896d0b4d86a11f9407ae382631c3ed1a2ef4986c1f6d5ad9ae7"
  end

  resource "incfontdisc" do
    url "https://github.com/InCom-0/incfontdisc/archive/44ad55ee92eb7b0a1e81562dc52bb6e09e2a1a5b.tar.gz"
    version "20260324"
    sha256 "8ce09819ca1ef0baa3261bceaa5cec2fee39e6829525b60b75b6f42653b27ba3"
  end

  resource "incplot-lib" do
    url "https://github.com/InCom-0/incplot-lib/archive/8450ea5cf94dc38018d2aa9d4d6452fcde6c911c.tar.gz"
    version "20261228"
    sha256 "53116e5e0af463b5db87fb1b8fba7616a92e5ca41abdff67f302fb85c985fb30"
  end

  resource "incstd" do
    url "https://github.com/InCom-0/incstd/archive/497c64529da04522a7c0ca546898027f52a60b6c.tar.gz"
    version "20260609"
    sha256 "606be0775078eb13157d9009ed4fefaeaed927bd6cc2bd9001bbcf662b7c968f"
  end

  resource "more_concepts" do
    url "https://github.com/MiSo1289/more_concepts/archive/ea5b6815f5929cdb086f76d43f3e9b122bbcaaeb.tar.gz"
    version "20210821"
    sha256 "3a9cdebb798d4dbc2e476d85f4eeece02795804c748eb13247815ff15ebfe933"
  end

  resource "otfccxx" do
    url "https://github.com/InCom-0/otfccxx/archive/0dbfee3cc0a5c85815c62a89a55ccde9ff6f4781.tar.gz"
    version "20261228"
    sha256 "b653cd7d0ec510efac7f3ec28a1705ace7ea1b1ca44cf36c8f8835eeed0a9687"
  end

  resource "ots" do
    url "https://github.com/InCom-0/ots_cmake/archive/bcf759acf253c10eeb108e27eb5c633ed38bac9e.tar.gz"
    version "20261126"
    sha256 "29ab86ecf5752adae10c4c0aeb2c30a5149b0f3fb63fd22dca64415f0e816dfc"
  end

  resource "sqlpp23" do
    url "https://github.com/rbock/sqlpp23/archive/refs/tags/0.67.tar.gz"
    sha256 "0d68ef950d59b2afb0d4212cb17132df4a256a2fc934844ff85e5c605db405ff"
  end

  resource "unordered_dense" do
    url "https://github.com/martinus/unordered_dense/archive/refs/tags/v4.8.1.tar.gz"
    sha256 "9f7202ec6d8353932ef865d33f5872e4b7a1356e9032da7cd09c3a0c5bb2b7de"
  end

  deny_network_access!

  def install
    # CPM asks for the exact releases that upstream downloads, which Homebrew's newer versions do not satisfy.
    inreplace "cmake/CPM_0.42.3.cmake", "find_package(${NAME} ${VERSION} ${EXTRA_ARGS} QUIET)",
                                        "find_package(${NAME} ${EXTRA_ARGS} QUIET)"

    # Link our libarchive directly. Upstream's wrapper project downloads CPM before it looks for libarchive.
    inreplace "CMake_dependencies.cmake",
              /CPMAddPackage\(\s+URI "gh:InCom-0.libarchive_superbuild#main".*?\n\)/m,
              "find_package(LibArchive REQUIRED)"

    args = %w[-DCPM_LOCAL_PACKAGES_ONLY=ON -DHOMEBREW_ALLOW_FETCHCONTENT=ON]
    resources.each do |r|
      r.stage buildpath/"vendor"/r.name
      args << "-DCPM_#{r.name}_SOURCE=#{buildpath}/vendor/#{r.name}"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    resources.each do |r|
      dir = buildpath/"vendor"/r.name
      terms = dir/"LICENSE"
      terms = dir/"LICENSE.txt" unless terms.exist?
      doc.install terms => "LICENSE.#{r.name}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/incplot --version")

    data = <<~JSONL
      {"state":"CA","pints":30,"bottles":14}
      {"state":"NY","pints":12,"bottles":22}
      {"state":"OR","pints":21,"bottles":16}
    JSONL
    output = pipe_output("#{bin}/incplot --barHM --monochrome --width 100", data, 0)
    assert_match "pints", output
    assert_match "bottles", output
    # Short labels are drawn vertically, one letter per row.
    assert_match(/C +N +O/, output)
    assert_match(/A +Y +R/, output)
    assert_match "█", output
  end
end
