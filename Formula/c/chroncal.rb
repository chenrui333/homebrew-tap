class Chroncal < Formula
  desc "Terminal-first calendar, todo, and journal manager"
  homepage "https://github.com/DouglasdeMoura/chroncal"
  url "https://github.com/DouglasdeMoura/chroncal/archive/refs/tags/v0.17.6.tar.gz"
  sha256 "fd708a76710f20b8a604ae379e84caf9c0c6ce3da8bd30d72efd3a36c4e61469"
  license "MIT"
  head "https://github.com/DouglasdeMoura/chroncal.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2586a22caf4e579cdaf1785de01baf8794d17a9f1e7df5c024477b0a361052a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7c4a58187e9e40d35494a7639831ee3e7c856a139dba9ab759ae949f656f6817"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7c4a58187e9e40d35494a7639831ee3e7c856a139dba9ab759ae949f656f6817"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e244dfd10c559a38c689b34b33896ea236e81a841df065230ae0a2b2a3a70172"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5974cb9468b3557114de546e241d6b2aced9e406fce943ed049fc6668b3cbd05"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/chroncal"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chroncal version")

    ENV["CHRONCAL_DB"] = testpath/"chroncal.db"
    assert_equal "[]\n", shell_output("#{bin}/chroncal todo list --output json")
  end
end
