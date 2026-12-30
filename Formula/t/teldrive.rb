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
    manifest_sha256 "bcb704c733c6960c5a477138d4010dca7ce53927d586874e2dcfa7e81b60087b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "98ace280fa83207e6cf3cb5fd07ad4680d6c6616492593b4fbb44027667c8c1b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "98ace280fa83207e6cf3cb5fd07ad4680d6c6616492593b4fbb44027667c8c1b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ff4105c069849f1fe7b82edcaea4661c2220e6f4fdff30b3242a49694e9cfd0c"
    sha256 cellar: :any,                 x86_64_linux:  "b9b7279e81d462740fca16eaf15a43b3db02355a4030e267e7b09d49186ccafc"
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
