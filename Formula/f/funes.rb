class Funes < Formula
  desc "Searchable memory of past AI agent sessions, exposed over MCP"
  homepage "https://github.com/huggingface/funes"
  url "https://github.com/huggingface/funes/archive/refs/tags/v1.16.0.tar.gz"
  sha256 "61d5dc0cd93028855da8369114e85e5506106019c7ff924951c469ecbb56a615"
  license "Apache-2.0"
  head "https://github.com/huggingface/funes.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e01364e3c7f04f1fa0c0ff1f34b34cc1e1948e4ae594b2885375d7b17634bfce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1a3305c5ec5ba7b93f519238e1df8c0b945c2fbe2ab8cfa5ab12350c7cb2573d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fa779ec66d342995f3cabf45809169f90a62226aa269e5c3db0827a241fc4494"
    sha256 cellar: :any,                 arm64_linux:   "516f56166902d9943038f750995fde5839198f6113d9fb8b982648b863c5705b"
    sha256 cellar: :any,                 x86_64_linux:  "502a39991d5e3cfc6f2c077b2f717119c2d423b5cccfaa2bb6bf39ca265e49bc"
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
