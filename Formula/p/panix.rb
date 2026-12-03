class Panix < Formula
  desc "Deploy Nix configurations across machines"
  homepage "https://github.com/mihakrumpestar/panix"
  url "https://github.com/mihakrumpestar/panix/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "cd5210e5fe670124495905c94d1361ab555ed4301c51896f3d54e1eb7ea00c41"
  license "AGPL-3.0-only"
  head "https://github.com/mihakrumpestar/panix.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5c219e612437fe1430e46e54f1b92569cf33fd187e5dc50544712dc94215cba7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1771d10f2e6f9689f3d9b8509fc570d8d9a7370df5780e19b7a10650986d7a0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1771d10f2e6f9689f3d9b8509fc570d8d9a7370df5780e19b7a10650986d7a0c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1776e8f0d55d6e7c91d1ef650aefc8938960eefb98e199f7a51e3777de054df1"
    sha256 cellar: :any,                 x86_64_linux:  "c69b3344d9c15c273eaa9f448306cc083d82f6e6cab370ac78ac1ee7ca7b8f76"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/panix"
    generate_completions_from_executable(bin/"panix", "completion", "--code")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/panix --version")
    output = shell_output("#{bin}/panix schema --output -")
    assert_match "Panix Configuration Schema", output
  end
end
