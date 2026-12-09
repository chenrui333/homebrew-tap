class SuperstarryeyesBit < Formula
  desc "CLI/TUI logo designer with ANSI fonts, gradients, shadows, and exports"
  homepage "https://github.com/superstarryeyes/bit"
  url "https://github.com/superstarryeyes/bit/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "7994db0bc23133fa8a47fde6145bf9063983d0735e891b7e108d1a544ad3925a"
  license "MIT"
  head "https://github.com/superstarryeyes/bit.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1a1075308f2b0ca2eb63072c2d24e8a36165b2a6600f88a880333fd3ee6c1d15"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b13f3d55516a2639c103a218c24f1720833177dd4895215df2ce6926e6afd9c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b13f3d55516a2639c103a218c24f1720833177dd4895215df2ce6926e6afd9c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "490ea348d4f1e246fed624200d5e150225d3dab3fef7a6840bba5f7c2c2bb4f6"
    sha256 cellar: :any,                 x86_64_linux:  "ec342c4be3e307ac543b499b313fff7961790e986a2024c55a78dedd9c8a00e1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w", output: bin/"bit"), "./cmd/bit"
  end

  test do
    assert_match "Available fonts", shell_output("#{bin}/bit -list")
  end
end
