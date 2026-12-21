class Envdiff < Formula
  desc "Tool to snapshot and diff environments"
  homepage "https://github.com/GBerghoff/envdiff"
  url "https://github.com/GBerghoff/envdiff/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "1c3acffe6d0a37e3d6f4514f4fb42fe60062a5e9f967afb714de6c5e89341943"
  license "MIT"
  head "https://github.com/GBerghoff/envdiff.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ba6f3620b370d238344580669596e59425ba87977c4d66a5726a8ee433d791fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3c8df48685cd0ef88d403f24c78a4e69f153f3068da9157edfd7205b12b6ae4f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3c8df48685cd0ef88d403f24c78a4e69f153f3068da9157edfd7205b12b6ae4f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5ec657c0a6521eaf901d29c0e3d9b6f8af256ee0cb2ec9c41eb9afc8b74d6183"
    sha256 cellar: :any,                 x86_64_linux:  "b843ad1653e265fb0df1e3021e7303cd205c8720d3f21189a09e0542bfee33ce"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/envdiff"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/envdiff --version")

    system bin/"envdiff", "init"
    assert_path_exists testpath/"envdiff.yaml"

    system bin/"envdiff", "snapshot", "-o", "snapshot.json"
    assert_path_exists testpath/"snapshot.json"

    output = shell_output("#{bin}/envdiff render snapshot.json")
    assert_match "SYSTEM", output
    assert_match "RUNTIME", output
  end
end
