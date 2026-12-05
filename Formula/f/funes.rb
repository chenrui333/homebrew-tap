class Funes < Formula
  desc "Searchable memory of past AI agent sessions, exposed over MCP"
  homepage "https://github.com/huggingface/funes"
  url "https://github.com/huggingface/funes/archive/refs/tags/v1.14.0.tar.gz"
  sha256 "6f4f57b27a1d44c72fb2458cf4c65c6bcf351bacb72c4838adb774768919ea74"
  license "Apache-2.0"
  revision 1
  head "https://github.com/huggingface/funes.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4a3b23f2f5dbe0a664857d5d65dbb350c8dbc1076db21aefaf814007cdb9cba7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "54d872faa8fbd52d690b9bb8c2038855b39b3bd1bb5402fa4f9a97539c098673"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2b014ce25c99dfad04d5ff94b1b5f29122a7b70fe1cdf59e685e86032a01a403"
    sha256 cellar: :any,                 arm64_linux:   "31e3001aaeeea465dd642610bf2da11bf281f2ea70bd567dc17cbaab47901e48"
    sha256 cellar: :any,                 x86_64_linux:  "1715047527b486e1b48df627e013c529a6e1e898590fe7edbb62f2161eb82761"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  deny_network_access!

  def fetch
    # Upstream release CI stamps the tag version over the development version.
    inreplace "Cargo.toml", /(\[package\]\nname = "funes"\nversion = )"[^"]+"/, "\\1\"#{version}\""
    inreplace "Cargo.lock", /(name = "funes"\nversion = )"[^"]+"/, "\\1\"#{version}\""
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/funes --version")

    output = shell_output("#{bin}/funes sessions --memory local 2>&1", 1)
    assert_match "no index yet", output
  end
end
