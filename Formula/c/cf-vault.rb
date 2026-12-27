# framework: cobra
class CfVault < Formula
  desc "Manage your Cloudflare credentials, securely"
  homepage "https://github.com/jacobbednarz/cf-vault"
  url "https://github.com/jacobbednarz/cf-vault/archive/refs/tags/v0.0.27.tar.gz"
  sha256 "e20adc683ea3f5eb38c920c78f6e1c68d662781b516531663fb44c1af72d5cf9"
  license "MIT"
  head "https://github.com/jacobbednarz/cf-vault.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d39ff574b75ff9ed63bd2d4ca2d1a0136a4862184717d962a8a3e5594be4b611"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c8a81117976dc19e02670eb124b84a96f879ffc39bd0455ffd98072474922688"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2ef4ae2117159b4fbee624460d05cecfb8abd45cbcb1bdb61a663f763c325ee0"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "48369f0e2563a8289b98a5b381b26af902dad8a52cc1748bf4834ba3c8330eec"
    sha256 cellar: :any,                 x86_64_linux:  "16111855ac49efba2829d34b61c1b9066eef5f116805247f555f9717ae375e22"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/jacobbednarz/cf-vault/cmd.Rev=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"cf-vault", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cf-vault version")

    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    (testpath/"config/cf-vault/config.toml").write <<~TOML
      [profiles.brew]
      email = "brew@example.com"
      auth_type = "api_key"
    TOML
    assert_match(/^brew\s+api_key\s+user\s+brew@example\.com/, shell_output("#{bin}/cf-vault list"))
  end
end
