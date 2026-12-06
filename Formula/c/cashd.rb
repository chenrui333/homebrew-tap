class Cashd < Formula
  desc "TUI for personal finance management"
  homepage "https://github.com/hzqtc/cashd"
  url "https://github.com/hzqtc/cashd/archive/refs/tags/0.2.0.tar.gz"
  sha256 "74525f8874119dd5b37ddc5ce6963f0448b4f5503cc24d6ec8edb7c3e106dc43"
  license "MIT"
  head "https://github.com/hzqtc/cashd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "56b5afe219494982016a8ff4f35491c8e95f6657df95dde682464faf36531c1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "56b5afe219494982016a8ff4f35491c8e95f6657df95dde682464faf36531c1d"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "56b5afe219494982016a8ff4f35491c8e95f6657df95dde682464faf36531c1d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1f64f7659449d699a579af5a2b0ed34debc9a73da44cbc2156c156f1eab0e49c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1a58cb6190c667bb80035d4f31f4ad4e7c431e62990e2442a1e09fe2d83844fa"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The 0.2.0 release embeds an outdated version file.
    (buildpath/".version").atomic_write "#{version}\n" unless build.head?
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cashd --version")
  end
end
