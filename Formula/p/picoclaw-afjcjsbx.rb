class PicoclawAfjcjsbx < Formula
  desc "Actively maintained PicoClaw fork with local and cloud AI agents"
  homepage "https://github.com/afjcjsbx/picoclaw"
  url "https://github.com/afjcjsbx/picoclaw.git",
      tag:      "v0.5.7",
      revision: "670beb872db70b2433632148e2da36e109a195f8"
  license "MIT"
  head "https://github.com/afjcjsbx/picoclaw.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bf76af76b47435313f86da99b543de7f207fbd81433309f6f0ca1a5ca91023ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6bcc186edb96d4eb6583d57027febed602159c1aab48cae5c4158a16371d51e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6bcc186edb96d4eb6583d57027febed602159c1aab48cae5c4158a16371d51e3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "df8d4d3518116bcdf0b280d517e61d8065262e6596d3b541aeb7748878160ab6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "0ee0ecda4e1b3618ebe4f7ab7f3dbc7266bdafe00f938532b1165b11a781db1a"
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
