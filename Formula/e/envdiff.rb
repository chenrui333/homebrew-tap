class Envdiff < Formula
  desc "Tool to snapshot and diff environments"
  homepage "https://github.com/GBerghoff/envdiff"
  url "https://github.com/GBerghoff/envdiff/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "1c3acffe6d0a37e3d6f4514f4fb42fe60062a5e9f967afb714de6c5e89341943"
  license "MIT"
  head "https://github.com/GBerghoff/envdiff.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0484a814ca34d26466210d362d277852a929574eeb89f15ee4d156e6beb250e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0f52ea472ef728a2990015872d41b771b2e884697c0ec56e519554c01cd82005"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0f52ea472ef728a2990015872d41b771b2e884697c0ec56e519554c01cd82005"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "573efd9855cf27ff9a150ea84f9bd7dfb4b0fd3d3778986df26a4b8ab768639f"
    sha256 cellar: :any,                 x86_64_linux:  "18136ab1b107e7d0ffd47faaff48f83021e5b40a3cf158e296d82844e57bee1b"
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
