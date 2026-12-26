class Incplot < Formula
  desc "Draw Unicode plots in the terminal from JSON, CSV and TSV data"
  homepage "https://github.com/InCom-0/incplot"
  url "https://github.com/InCom-0/incplot/archive/refs/tags/v1.0.3.tar.gz"
  sha256 "729e555a3d76ff7b54c6ea3908ae5cd787c6d62066874827aff8f9b8e01b7c52"
  license "MIT"

  # Upstream also tags dated snapshots.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0f9c3aeaeba4d80cdcfd9c2af3fefdf4da5313f42c05ce2e73fca461c0995681"
    sha256 arm64_tahoe:   "57bc27392e9fd7eef0705931767936dc21731fdff54c889e199dc2e136df5517"
    sha256 arm64_sequoia: "23ef8bbc0d36daecfead61103cb8702b2ed458f32dbc0624c67aef33bfa6f331"
    sha256 arm64_linux:   "f8cfddef9d1934245f15c64b895ea20256e58d3b423575cd5ab17704a48c246c"
    sha256 x86_64_linux:  "32b3c4362a8027dec1bfc0129f9696817319d277b9d37f2476b0028c1ffefff6"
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
  # commits that were current when the release was tagged.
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
    url "https://github.com/InCom-0/incplot-lib/archive/d552ec1f5b49e7a29b39c1718fab1df7eb0d0708.tar.gz"
    version "20260619"
    sha256 "efd0c68c0c0d867e33f355a6eca5c9385abc97c69f5a32ab6d993b67dfeb9c97"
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
    url "https://github.com/InCom-0/otfccxx/archive/d16b56863584aefc45851abf4dfad6b86b771b8a.tar.gz"
    version "20260515"
    sha256 "7f4ef888b97131c6cbaab37504d2b0915b2f35c1153005b2c844fcf2312a9f1f"
  end

  resource "ots" do
    url "https://github.com/InCom-0/ots_cmake/archive/a91b3b36486d4a24451f7bd7113c7cf13cf6da7e.tar.gz"
    version "20260619"
    sha256 "473d0baff8b97fe2ed0933ad9cca57f16a5714685d21ce22a5c20784aa3dc7a1"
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

    # Short labels lose their last character and can end in broken UTF-8.
    # TODO: Remove when a release includes https://github.com/InCom-0/incplot-lib/pull/1.
    inreplace "vendor/incplot-lib/src/private_inc/incplot-lib_private/plot_structures_impl.hpp" do |s|
      s.gsub! "(realMaxLabelSize + labelWidth - 1 - pureVertical) / labelWidth",
              "(realMaxLabelSize + labelWidth - 1) / labelWidth"
      s.gsub! "res_oneLine.append(tmpLine.begin() + startOffset, tmpLine.begin() + startOffset + labelWidth);",
              <<~CPP
                auto const first = detail::conv_utf8CharCount_to_charCount(tmpLine, startOffset);
                auto const last  = detail::conv_utf8CharCount_to_charCount(tmpLine, startOffset + labelWidth);
                res_oneLine.append(tmpLine, first, last - first);
              CPP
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
