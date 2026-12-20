class PicoclawAfjcjsbx < Formula
  desc "Actively maintained PicoClaw fork with local and cloud AI agents"
  homepage "https://github.com/afjcjsbx/picoclaw"
  url "https://github.com/afjcjsbx/picoclaw.git",
      tag:      "v0.5.10",
      revision: "d120d868a6a628873324a211bf1bd79461e892bf"
  license "MIT"
  head "https://github.com/afjcjsbx/picoclaw.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5a81f647ea1bc81ae8674dd6ce9debdea8628c68b10c5134e9514f8767b7298d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7564296b13bf88aa768c13a40538bf8a34c112bcd0773479302cb52cba0bdc09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7564296b13bf88aa768c13a40538bf8a34c112bcd0773479302cb52cba0bdc09"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "fe660a1b444c7f6b72c0b559822d53eaded3a2a8c65068a92acf6d5ad508caa2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "053ff2c2abd774ef97537b043a096f920b32e5770976497ab82ce0300b89e078"
  end

  depends_on "go" => :build

  conflicts_with "picoclaw", because: "both install a picoclaw executable"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/afjcjsbx/picoclaw/pkg/config.Version=#{version}"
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
