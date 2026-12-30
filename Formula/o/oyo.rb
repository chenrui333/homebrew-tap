class Oyo < Formula
  desc "Step-through diff viewer"
  homepage "https://github.com/ahkohd/oyo"
  url "https://github.com/ahkohd/oyo/archive/refs/tags/v0.1.73.tar.gz"
  sha256 "ce2a47a5fa438b2882dfd3854d1148b1b9418f96367dd69769bf79c3eaad1a2a"
  license "MIT"
  head "https://github.com/ahkohd/oyo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fa3b816200541bc1a92cad47c7a8966e6fa16bb2fd6e45eaa16b26098e94b715"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a9bdf179094448a7c5a7abcb03ddf90c73e57188b52f2a4bf1f441e15e4d7b0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cb92b08928a5c228e3badf8c7f204049df3549ceb4948fdb4c98c7810961a1fa"
    sha256 cellar: :any,                 arm64_linux:   "8d0a86e8727ada43b258280968ee9f241aa108e0726593928474153767811bfb"
    sha256 cellar: :any,                 x86_64_linux:  "a1a8717ae1f368fd60181729a4ac3aa6a05cfdacc4843d1f354269ff344f3082"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "oniguruma"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/oyo")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oy --version")
    assert_match "github", shell_output("#{bin}/oy themes")
  end
end
