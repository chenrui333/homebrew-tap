class Notox < Formula
  desc "Clean up file names with unsafe or non-ASCII characters"
  homepage "https://github.com/Its-Just-Nans/notox"
  url "https://github.com/Its-Just-Nans/notox/archive/refs/tags/1.5.0.tar.gz"
  sha256 "4af84620290a216c18d03b9c8f2cb8cf4eff9909f32d0cd67dbca3b1b92079ec"
  license "MIT"
  head "https://github.com/Its-Just-Nans/notox.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d76829f2aa0e7582b1d58fcbb64f3760f0064c625a1d0f51a9451a96a54b44a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ccda1e3b4184b00080c983e0fcf798544c76877e5d1982d98a2e6a7b883191fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8626f03733dee4b6fecec3e046c9b7a2898f9e147a45d078afcfcec5e5a0a702"
    sha256 cellar: :any,                 arm64_linux:   "d34cef7e7e016bdbf3e36a323244769c0f2f9692187037f5a8d6be93c076c426"
    sha256 cellar: :any,                 x86_64_linux:  "e84ffb55eb4945aa08308c0a356f83f4578810e16353de6f5f80eb15656047f2"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Upstream exits with status 1 after printing the version.
    assert_match version.to_s, shell_output("#{bin}/notox --version", 1)

    touch "my file.txt"
    change = { "path" => "my file.txt", "modified" => "my_file.txt", "error" => "dry-run" }
    assert_equal [change], JSON.parse(shell_output("#{bin}/notox --json 'my file.txt'"))
    assert_path_exists testpath/"my file.txt"

    system bin/"notox", "--do", "my file.txt"
    assert_path_exists testpath/"my_file.txt"
    refute_path_exists testpath/"my file.txt"
  end
end
