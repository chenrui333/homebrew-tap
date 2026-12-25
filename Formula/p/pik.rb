class Pik < Formula
  desc "Interactive TUI for finding and killing processes"
  homepage "https://github.com/jacek-kurlit/pik"
  url "https://github.com/jacek-kurlit/pik/archive/refs/tags/1.0.1.tar.gz"
  sha256 "633d115fb93004ee29ddf154adc433bd2a042b00193b6c52e9918d7610107754"
  license "MIT"
  head "https://github.com/jacek-kurlit/pik.git", branch: "main"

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
