class Teldrive < Formula
  desc "Utility to organize, manage, and sync Telegram files locally"
  homepage "https://teldrive-docs.pages.dev/"
  url "https://github.com/tgdrive/teldrive/archive/refs/tags/2.0.21.tar.gz"
  sha256 "ba8e98937da76882f03ff54c0a48d449e76be2e82ae3efd78d0ebe808cdd7143"
  license "MIT"
  revision 1
  head "https://github.com/tgdrive/teldrive.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a7e63684441db8d22922bcb0181f4ea065ffba46440a01b1fabadbff94ef75cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fdcb8e7ef8f929e7e7c2e5d35fe473a8e126c336f73ded1baf862cfdc462d1ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fdcb8e7ef8f929e7e7c2e5d35fe473a8e126c336f73ded1baf862cfdc462d1ce"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "59e5d9fb76bca798c937ce9c7b6e80249b1ba3da9a4322cbfacb82dc7eac1809"
    sha256 cellar: :any,                 x86_64_linux:  "5f41dca371bdc17217a41ec126830490c8d64de6bd90ffc860befe250fbc22c0"
  end

  depends_on "bun" => :build
  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "bun", "install", "--frozen-lockfile", "--cwd", "ui"
  end

  def install
    # Leave updates to Homebrew, as upstream leaves them to Nix. This covers `teldrive update` and the web interface.
    message = "installed with Homebrew; run brew upgrade teldrive"
    inreplace "internal/updater/updater.go" do |s|
      check = "func (s *Service) inspectEnvironment(allowDev bool) (bool, BlockReason, string) {\n"
      s.gsub! check, <<~GO
        #{check.chomp}
        	if exePath, err := s.resolveExecutablePath(); err == nil && strings.Contains(exePath, "/Cellar/") {
        		return false, BlockReasonNix, exePath
        	}
      GO
      s.gsub! "running from an immutable Nix store; update via Nix", message
    end
    inreplace "cmd/teldrive/update.go", "status.BlockReason)", "\"#{message}\")"
    inreplace "ui/src/lib/locales.ts", /("update\.blockedNix":\s*)"[^"]*"/,
              '\1"Installed with Homebrew. Run brew upgrade teldrive to update."'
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
    assert_match "run brew upgrade teldrive", shell_output("#{bin}/teldrive update --force 2>&1", 1)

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
