class Teldrive < Formula
  desc "Utility to organize, manage, and sync Telegram files locally"
  homepage "https://teldrive-docs.pages.dev/"
  url "https://github.com/tgdrive/teldrive/archive/refs/tags/2.0.18.tar.gz"
  sha256 "315b2243e7d771925cd828cf5cd51384497b27b658b6d426fd9c21237b08a148"
  license "MIT"
  head "https://github.com/tgdrive/teldrive.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9c428a157cb70c2caf1675163d4b5af359cd48272ede14d097eea129495aba1a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8f896580445346b52e7b936dc86ef965fb4eaa033420d7e5635fc454c5ae6146"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8f896580445346b52e7b936dc86ef965fb4eaa033420d7e5635fc454c5ae6146"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "27251aef75101aa92f532e0df22b39c8dd011eba742878b0dd49cae5165d25df"
    sha256 cellar: :any,                 x86_64_linux:  "8a3f139461417b363cc021c559de3596c5d86e732381d1b397f80e1ea3cd497b"
  end

  depends_on "bun" => :build
  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "bun", "install", "--frozen-lockfile", "--cwd", "ui"
  end

  def install
    system "bun", "run", "--cwd", "ui", "build"

    ldflags = %W[
      -s -w
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/teldrive"

    generate_completions_from_executable(bin/"teldrive", shell_parameter_format: :cobra)
  end

  test do
    assert_match "teldrive #{version}", shell_output("#{bin}/teldrive version")

    (testpath/".teldrive/config.toml").write <<~TOML
      [database]
      url = "postgres://user:password@localhost/dbname"

      [security]
      signing-key = "test-signing-key-0123456789abcdef0123456789"
      data-key = "test-data-key-0123456789abcdef0123456789abcd"
    TOML

    output = shell_output("#{bin}/teldrive check 2>&1", 1)
    assert_match "initialize TelDrive", output
    assert_match "failed to connect to `user=user database=dbname`", output
  end
end
