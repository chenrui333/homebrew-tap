class PicoclawAfjcjsbx < Formula
  desc "Actively maintained PicoClaw fork with local and cloud AI agents"
  homepage "https://github.com/afjcjsbx/picoclaw"
  url "https://github.com/afjcjsbx/picoclaw.git",
      tag:      "v0.5.11",
      revision: "3f464d8e00a877ea111d93b2210a94f68a466a77"
  license "MIT"
  head "https://github.com/afjcjsbx/picoclaw.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d4096456787c82d0744c92cf0f15c6ffb878e0babe9a1cff2a96667de5004fd4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1b8e278fa4775c9dd9556cb9405c986202a267407334963ed6a730ab42908a52"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1b8e278fa4775c9dd9556cb9405c986202a267407334963ed6a730ab42908a52"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "80912533cc5a1743c59ca3c2ccbeeaf3baa522f6883923edd3cb06e113d71198"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5818b6797a690fc6e8669dd4d7b61918d3f401e89b80eb02f0c14c842bcdc6c9"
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
