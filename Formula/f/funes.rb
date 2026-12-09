class Funes < Formula
  desc "Searchable memory of past AI agent sessions, exposed over MCP"
  homepage "https://github.com/huggingface/funes"
  url "https://github.com/huggingface/funes/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "aba413e142950602dd32bbb745dcb9744def5bf1b972733925940fdbdf4d6354"
  license "Apache-2.0"
  head "https://github.com/huggingface/funes.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6b400694e250ef4a076059dfd96dc7d6417174246fefa5337d8ae06f74cc029f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5be7a5c7a672344f22934aecc8a05366655ecd654ee10948e0d26a9099f22393"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2039b899862317e32f632da504ccfe2063592ce99ddb67293d43a22469e50f4f"
    sha256 cellar: :any,                 arm64_linux:   "c7bfba9323656883629befc060facf712e4deecc0ad08ee1a38847aa84a49d2f"
    sha256 cellar: :any,                 x86_64_linux:  "60d01eb83c453b8260802257037cd2e4c90254762f8af08e10cfc8572554abfd"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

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
