class Teldrive < Formula
  desc "Utility to organize, manage, and sync Telegram files locally"
  homepage "https://teldrive-docs.pages.dev/"
  url "https://github.com/tgdrive/teldrive/archive/refs/tags/2.0.21.tar.gz"
  sha256 "ba8e98937da76882f03ff54c0a48d449e76be2e82ae3efd78d0ebe808cdd7143"
  license "MIT"
  head "https://github.com/tgdrive/teldrive.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8e649d12e08a202d5bec5b418c875ee079fab2533d76c30c977f41b1e5fcbed4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a93abb6260ffefcc80a3cab0604301ce6d28d3bbfeba0efc501112798bc32690"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a93abb6260ffefcc80a3cab0604301ce6d28d3bbfeba0efc501112798bc32690"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3d355e10b84fcdf83f756e318542c9d7a31f27c988865b0a487af1102b37d103"
    sha256 cellar: :any,                 x86_64_linux:  "87f77aed8267b1e5a5fd388e433b21b89bce7174735172adcb6e3caf5fb854da"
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
