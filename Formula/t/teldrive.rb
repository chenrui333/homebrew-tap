class Teldrive < Formula
  desc "Utility to organize, manage, and sync Telegram files locally"
  homepage "https://tgdrive.github.io/teldrive/"
  url "https://github.com/tgdrive/teldrive/archive/refs/tags/2.0.22.tar.gz"
  sha256 "4ef13d927016b75dbdd9e1afa6c265cd794046d175f0eb3e75e246fa01ad9eb7"
  license "MIT"
  head "https://github.com/tgdrive/teldrive.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cd65afed0374fc5c713c497fe868b0b115abb17504a8b0da1857e30b79bca1a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0dd228a18fa9090aa589c426ce1572b39cdfdd9aa3f54f20b6641df9f3dd388f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0dd228a18fa9090aa589c426ce1572b39cdfdd9aa3f54f20b6641df9f3dd388f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "163d42e7134351310feb62a2c9ff98671ef3e7530a8e59b86ceb3143d7662a4a"
    sha256 cellar: :any,                 x86_64_linux:  "354b9ec73fe33e632b3652ffafb965d5582de8edb06615867ad09f1cbf521822"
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
