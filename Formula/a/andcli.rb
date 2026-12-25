class Andcli < Formula
  desc "View 2FA tokens from encrypted vaults in the terminal"
  homepage "https://github.com/tjblackheart/andcli"
  url "https://github.com/tjblackheart/andcli/archive/refs/tags/v2.9.1.tar.gz"
  sha256 "c8d95c21b0cc58ab1352449f994efee30697c4326aee0a11115c1cea0dadf145"
  license "MIT"
  head "https://github.com/tjblackheart/andcli.git", branch: "main"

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
