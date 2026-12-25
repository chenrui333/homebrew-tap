class Headscale < Formula
  desc "Open source, self-hosted implementation of the Tailscale control server"
  homepage "https://github.com/juanfont/headscale"
  url "https://github.com/juanfont/headscale/archive/refs/tags/v0.29.9.tar.gz"
  sha256 "da22d4b2abaa40290de89de672dd390435cc919febe5e64f72b64b341e2bfe2e"
  license "BSD-3-Clause"
  head "https://github.com/juanfont/headscale.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1bfe08d06100972d303f8577a90aac9a9460d6f5f96e48b94b8d7050a6b57a55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "99829c82fbc337043fb1e2fa75a9f4253936901bf96bfaa99354eefa5094170d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "da810e54e26f9f5e85a1e26ae7c9d09ba5bb0e6aa0534ba91789d2fec75be2f3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "677a03b92d61c153bf61773f69f072617590cc12e361de937a056ddf065c7ad1"
    sha256 cellar: :any,                 x86_64_linux:  "69d955fb4f58254f0c3fe5f30c74946cafc79716fd542284bd119f914f1aafc2"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Version comes only from module build info, which is "(devel)" for source archives.
    inreplace "hscontrol/types/version.go", 'Version:   "dev"', "Version:   \"#{version}\""

    system "go", "build", *std_go_args, "./cmd/headscale"

    generate_completions_from_executable(bin/"headscale", shell_parameter_format: :cobra)
  end

  test do
    ENV["HEADSCALE_DISABLE_CHECK_UPDATES"] = "true"
    assert_match version.to_s, shell_output("#{bin}/headscale version")

    config = testpath/"config.yaml"
    config.write("server_url: invalid\n")
    output = shell_output("#{bin}/headscale --config #{config} configtest 2>&1", 1)
    assert_match "server_url must start with https:// or http://", output
  end
end
