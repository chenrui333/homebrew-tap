class PicoclawAfjcjsbx < Formula
  desc "Actively maintained PicoClaw fork with local and cloud AI agents"
  homepage "https://github.com/afjcjsbx/picoclaw"
  url "https://github.com/afjcjsbx/picoclaw.git",
      tag:      "v0.5.8",
      revision: "69a7d9013103430d02b8014ed42428f90920e441"
  license "MIT"
  head "https://github.com/afjcjsbx/picoclaw.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f0b096d20f38b3e73cbd647fb599f1e77a457af12724890287f7241c95ac7320"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "270d33c750fb415e10194720b021beecf66faf8cb0fa53f52faf9bf50ba09118"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "270d33c750fb415e10194720b021beecf66faf8cb0fa53f52faf9bf50ba09118"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5bf5977c39cff7102925cae94a0b23d186b749c04a751315c78888cca975337e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ff2bb219047c6b227c6a43f30cc0b1e3e2064ef966a9e7410273367bf45cb0ae"
  end

  depends_on "go" => :build

  conflicts_with "picoclaw", because: "both install a picoclaw executable"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/sipeed/picoclaw/pkg/config.Version=#{version}"
    system "go", "build", *std_go_args(output: bin/"picoclaw", ldflags:), "-tags=goolm,stdjson", "./cmd/picoclaw"
    generate_completions_from_executable(bin/"picoclaw", shell_parameter_format: :cobra)
  end

  def caveats
    <<~EOS
      This is afjcjsbx's maintained fork, not sipeed/picoclaw.
      Run `picoclaw onboard` to create your configuration and embedded workspace.
      Provider credentials and local model downloads are configured at runtime.
      This formula installs the CLI and gateway, not the separate web launcher.
    EOS
  end

  service do
    run [opt_bin/"picoclaw", "gateway"]
    keep_alive true
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/picoclaw version")
    system bin/"picoclaw", "--no-color", "onboard"
    (testpath/".picoclaw/config.json").atomic_write "{not-json\n"
    # Upstream status reports config parse errors without a nonzero exit.
    output = shell_output("#{bin}/picoclaw --no-color status")
    assert_match "Error loading config:", output
    assert_match "invalid character", output
  end
end
