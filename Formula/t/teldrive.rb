class Teldrive < Formula
  desc "Utility to organize, manage, and sync Telegram files locally"
  homepage "https://teldrive-docs.pages.dev/"
  url "https://github.com/tgdrive/teldrive/archive/refs/tags/2.0.16.tar.gz"
  sha256 "032b3ababd1276f7ef81622176671e8c729c90ff74459f67abbbddefc336fb8b"
  license "MIT"
  head "https://github.com/tgdrive/teldrive.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a4c55eb6a15139e9c467436877bb3486a24a50d2a5d0d4838310c4be3e68536e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "79b39469586ca9088e1baf3090be0f3c49a3da1ebbf9538d4e715ce0ff06c013"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "79b39469586ca9088e1baf3090be0f3c49a3da1ebbf9538d4e715ce0ff06c013"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c58567eb0b987f222b9343e3a7493a24b6e0a765195657fd459ad7fb6bbe3487"
    sha256 cellar: :any,                 x86_64_linux:  "8b0609231465fbbc7d5cc05c92d10f085387158e7a2aa7f90c124f579cfe2dc3"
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
