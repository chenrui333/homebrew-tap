class Pik < Formula
  desc "Interactive TUI for finding and killing processes"
  homepage "https://github.com/jacek-kurlit/pik"
  url "https://github.com/jacek-kurlit/pik/archive/refs/tags/1.0.1.tar.gz"
  sha256 "633d115fb93004ee29ddf154adc433bd2a042b00193b6c52e9918d7610107754"
  license "MIT"
  head "https://github.com/jacek-kurlit/pik.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "43834607825a67aedbe1618de2ed5a5b1bfc708dcddd32ba98e43571de928b03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1bc2ff33dc51e5e245cc0add42f5f45a01cb50f52104b6afdcce236c86ea4f6a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bae91842e743799479a16dec000c2766fed61a6212ae1903996a76db6d3fb392"
    sha256 cellar: :any,                 arm64_linux:   "9ccd61f637298e5399bdf21feba1b2de6439151b745c3e54283c79e2b5923de8"
    sha256 cellar: :any,                 x86_64_linux:  "2127e60ac728af1ad2d16d7bcc80707d5d57635a129baeed8f9752bbd628fe7a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pik --version")

    config = testpath/".config/pik/config.toml"
    config.dirname.mkpath
    config.write <<~TOML
      screen_size = { height = 41 }

      [ignore]
      threads = false
    TOML
    output = shell_output("#{bin}/pik --print-config")
    assert_match "height = 41", output
    assert_match "threads = false", output
    assert_match "other_users = true", output

    config.atomic_write "screen_size = \"huge\"\n"
    output = shell_output("#{bin}/pik --print-config 2>&1", 1)
    assert_match "Failed to deserialize merged config", output
    refute_match "panicked", output
  end
end
