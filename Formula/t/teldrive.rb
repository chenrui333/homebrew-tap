class Teldrive < Formula
  desc "Utility to organize, manage, and sync Telegram files locally"
  homepage "https://teldrive-docs.pages.dev/"
  url "https://github.com/tgdrive/teldrive/archive/refs/tags/2.0.18.tar.gz"
  sha256 "315b2243e7d771925cd828cf5cd51384497b27b658b6d426fd9c21237b08a148"
  license "MIT"
  head "https://github.com/tgdrive/teldrive.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c9340d59f6e3e452947b1223be326d3c732367d354b1d7a468d8ebaa4e6988f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b90d9d26bf57d9f03dafe570890be094beb090939d5f8fb351e07752f1d59dd3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b90d9d26bf57d9f03dafe570890be094beb090939d5f8fb351e07752f1d59dd3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ff411f9da8401cb98b152df4b52d82b7f1a964487cb57bee101f0328b797f5d6"
    sha256 cellar: :any,                 x86_64_linux:  "319cce6b0f6f2ba709c3649230cf5937c62e223f800b7100095c35e31bf0a29f"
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
