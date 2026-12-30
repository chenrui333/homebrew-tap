class Rustormy < Formula
  desc "Minimal neofetch-like weather CLI"
  homepage "https://github.com/Tairesh/rustormy"
  url "https://github.com/Tairesh/rustormy/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "0e58eca90b1c14b84d99ccdaa79d638f1b350cface8ab54e3a3c4405f97ebccf"
  license "MIT"
  head "https://github.com/Tairesh/rustormy.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a44e3e3535641de967dc5b1ad073b11dc9d7be3944a3e28a39e5877f18ae6e73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b9ce9212e9e8291429cbf07575578d9ec7b9a83974462449fb57488354e51507"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "be4695eae958a94ce1dc84755510578fdb7737e77275243aa6965df5d6c07ee1"
    sha256 cellar: :any,                 arm64_linux:   "a9b4e1a60b393efce85081556083aba743888bfc8a299c309bbd21b6291915bf"
    sha256 cellar: :any,                 x86_64_linux:  "8b790b058eaa0f3fbd43cd96e35c373ec714919bdd9ba233e8df7d140067defe"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rustormy --version")
    assert_match "Cache cleared successfully.", shell_output("#{bin}/rustormy --clear-cache")
  end
end
