class Funes < Formula
  desc "Searchable memory of past AI agent sessions, exposed over MCP"
  homepage "https://github.com/huggingface/funes"
  url "https://github.com/huggingface/funes/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "aba413e142950602dd32bbb745dcb9744def5bf1b972733925940fdbdf4d6354"
  license "Apache-2.0"
  head "https://github.com/huggingface/funes.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "61794a80d6e4e746d8bc9e970c271660e42373268adee442d23926e2f0cd06bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "01b0d73bac99b421be04c2b9947b41944a7c0da564ef719e2877bb78f186a4d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c1cda7a8f96dded6673c894a7da10446a12fb107def95ca744e3a3f8273f4e52"
    sha256 cellar: :any,                 arm64_linux:   "2e696f2489ad54dc681d1ee15a1ec81dd4e4507efaa53dd7eb184af9f08a4eb8"
    sha256 cellar: :any,                 x86_64_linux:  "39d781a4df66158a71a81fa4c4c886c1ac54dc437dc2c0dc069a23eadd53fcef"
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
