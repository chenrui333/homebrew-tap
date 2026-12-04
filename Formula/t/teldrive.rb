class Teldrive < Formula
  desc "Utility to organize, manage, and sync Telegram files locally"
  homepage "https://teldrive-docs.pages.dev/"
  url "https://github.com/tgdrive/teldrive/archive/refs/tags/2.0.16.tar.gz"
  sha256 "032b3ababd1276f7ef81622176671e8c729c90ff74459f67abbbddefc336fb8b"
  license "MIT"
  head "https://github.com/tgdrive/teldrive.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1e4b41385d735d8c8362e53c05dc7c48ecf67d0433bc22331e368f43b8cf0929"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4401e22b83163923fc29ee6a37c4743d03ab0b89123c13c7e009520f66ce8064"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4401e22b83163923fc29ee6a37c4743d03ab0b89123c13c7e009520f66ce8064"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "77fb08405852af6990f268186e17112600a3127959b0acdd1d06224f0dc7e27b"
    sha256 cellar: :any,                 x86_64_linux:  "cebc335fcd71324cbab760b93f943acc7875e5f815315167475af87b423bb085"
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
