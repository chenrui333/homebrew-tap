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
    manifest_sha256 "a19e3a6f0491e40818dd45094a3fed77d324fb3018bc91850a4b261a27cd0afe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fabff74c926e6dc21183f19f9d51a0d9f20c5ed758929e182a54a0467d9042f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2e0c0e94c113e24b9727b23baeb9435e74677dfa6cb90ac2ef4043bbad783ee6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e11007c8dcbda14af941637add6c32d791451b8a0af4b059e8777d94bcffeb71"
    sha256 cellar: :any,                 x86_64_linux:  "79a34a9d7c39764b2b44c95686e9c567b316a7302bf704cb9bcc531ef5c574e2"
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
