class Pam < Formula
  desc "Minimal CLI tool for managing and executing SQL queries with a TUI"
  homepage "https://github.com/eduardofuncao/squix"
  url "https://github.com/eduardofuncao/squix/archive/refs/tags/v0.6.0-beta.tar.gz"
  sha256 "99beae92c03e61c8d1b21f966f6b3f724f566be53aef54ded185c2011938d9c4"
  license "MIT"
  revision 1
  head "https://github.com/eduardofuncao/squix.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+-beta)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9b712eae8df224e7b2f8bcf5849a893b209383d8160e7702ffdf8858c63b3894"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9e76f7ebd3f721acb6547c7013eddb418c70833995a01e22ff4e4256597334c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9eaffd7822521b39bee4164383842148740495d21af15d39f0d265296276977e"
    sha256 cellar: :any,                 arm64_linux:   "6ed294ed8cabf814bf5353115f6f386e9324cba999dc0e11f4ce3af24340cf6b"
    sha256 cellar: :any,                 x86_64_linux:  "8f077859c3dc4be5922af54d838d2cbb1f488228db4ad6cf63fcd91d2035443f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    # Upstream renamed the project from pam to squix; keep a pam shim for this tap formula name.
    ldflags = "-X main.Version=#{version}"
    system "go", "build", *std_go_args(output: bin/"squix", ldflags:), "./cmd/squix"
    bin.install_symlink "squix" => "pam"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/squix --version")

    output = shell_output("#{bin}/pam list connections")
    assert_match "No connections configured", output
    assert_equal shell_output("#{bin}/squix --version").strip, shell_output("#{bin}/pam --version").strip

    # DuckDB is only included in builds with cgo.
    system bin/"squix", "init", "local", "duckdb", testpath/"test.duckdb"
    assert_match "7006652", shell_output("#{bin}/squix run 'select 1234 * 5678 as answer' --format csv")
  end
end
