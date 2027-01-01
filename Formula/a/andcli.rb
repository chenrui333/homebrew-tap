class Andcli < Formula
  desc "View 2FA tokens from encrypted vaults in the terminal"
  homepage "https://github.com/tjblackheart/andcli"
  url "https://github.com/tjblackheart/andcli/archive/refs/tags/v2.9.2.tar.gz"
  sha256 "c9d26a2c3f1b7a7143ac440f518cba9fc9672234cb7a4ab4e39ad4acfa7fa5ee"
  license "MIT"
  head "https://github.com/tjblackheart/andcli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6f5f4d755c4564f9e1aba7ab36f54685c63df27ce95e69c3eaa70e6874d70ac3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "522b4e5a219a6cff161f926d5c290687d1e64c3d7ce78a9546ceaf4c85269f2f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "522b4e5a219a6cff161f926d5c290687d1e64c3d7ce78a9546ceaf4c85269f2f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "09f4c6713738daa773969494e517ae5de18efbfbb55bf6eb667e5d9ad6eb6734"
    sha256 cellar: :any,                 x86_64_linux:  "e53f10cfc33ca4edecfb1c99369e6ed475c134159679046defe56146bf8b2c6c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/tjblackheart/andcli/v2/internal/buildinfo.AppVersion=v#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/andcli"
  end

  test do
    require "openssl"

    assert_match version.to_s, shell_output("#{bin}/andcli --version")

    # Build an andOTP backup: iterations, salt, IV, then AES-256-GCM data and tag.
    entries = [{ secret: "BREWBREWBREWBREW", issuer: "Homebrew", label: "brew",
                 digits: 6, type: "TOTP", algorithm: "SHA1", period: 30 }]
    salt = "homebrewsalt"
    iv = "homebrew-iv1"
    cipher = OpenSSL::Cipher.new("aes-256-gcm").encrypt
    cipher.key = OpenSSL::PKCS5.pbkdf2_hmac("brewtest", salt, 1000, 32, "SHA1")
    cipher.iv = iv
    data = cipher.update(JSON.generate(entries)) + cipher.final + cipher.auth_tag
    (testpath/"vault.aes").binwrite([1000].pack("N") + salt + iv + data)

    command = "#{bin}/andcli --type andotp --passwd-stdin --query Homebrew vault.aes"
    assert_match(/Homebrew \d{6} \d+s/, pipe_output(command, "brewtest\n", 0))
    assert_match "message authentication failed", pipe_output("#{command} 2>&1", "wrong\n", 1)
  end
end
