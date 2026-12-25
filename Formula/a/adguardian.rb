class Adguardian < Formula
  desc "Terminal traffic monitor and statistics for AdGuard Home"
  homepage "https://github.com/Lissy93/AdGuardian-Term"
  url "https://github.com/Lissy93/AdGuardian-Term/archive/refs/tags/1.8.0.tar.gz"
  sha256 "243da5db4d751cd5e30a5848a8aa07342886409039d03156c883e59f06fdb8a0"
  license "MIT"
  head "https://github.com/Lissy93/AdGuardian-Term.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "943d6f205680686a9547bcde8c7c445eed53f0391e28cd32bb80eafee39dbddd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "afbf9d29953803f221984df644e4a0382a6b051615199db99d65ecd595a3dadd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "85b95aa0b7a75a632d3af0da6c1ae982b1e88b677659f0764ae9eddd122cce29"
    sha256 cellar: :any,                 arm64_linux:   "62d5ff2846072ad2ed630c47c5439474a4873a99e1db4ccca41787bcd7bfe65a"
    sha256 cellar: :any,                 x86_64_linux:  "66594048c278f100d92fc32f5ef72662791ffdbaa39695c106b1cd2579b930db"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Work around superenv breaking aws-lc-sys `-O0` needed to build CPU Jitter RNG
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    args = %w[--adguard-ip 127.0.0.1 --adguard-port 1 --adguard-username brew --adguard-password secret]
    output = shell_output("#{bin}/adguardian #{args.join(" ")} 2>&1", 1)
    assert_match "ADGUARD_USERNAME is set to brew", output
    assert_match "ADGUARD_PASSWORD is set to ******", output
    assert_match "Could not reach AdGuard at 127.0.0.1:1 after 3 attempts", output
    refute_match "panicked", output
  end
end
