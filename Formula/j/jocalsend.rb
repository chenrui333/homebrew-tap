class Jocalsend < Formula
  desc "Rust terminal client for Localsend"
  homepage "https://git.kittencollective.com/nebkor/joecalsend"
  url "https://static.crates.io/crates/jocalsend/jocalsend-1.6.180339887.crate"
  sha256 "68d6873338af44ae4fd6437a77e46837d84fa45d771ffbb989329c15a770a8f7"
  # https://git.kittencollective.com/nebkor/joecalsend/src/branch/main/LICENSE.md
  # dual license
  # license :unfree
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d48c72d48b4144076ea6460150050a21f81b3f0a967c2ba2ff89f788e3ad4602"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5e1146233b0acf9cea035354dd4fb8e6691683fd6c0db119fc777eedd61a3893"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1dfaab530eae260aa3da2a38ac945e8702826a74e1adc60107e23e2e08033f87"
    sha256 cellar: :any,                 arm64_linux:   "6b95fb3c1d2e2b883b16750df389d843abf072589a7bda9278845ddad76f9fd2"
    sha256 cellar: :any,                 x86_64_linux:  "ff1e2b6293d14044b2e374ced68440c410e44cec3aebc26a6229cdd24249feb9"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  # The only runtime path starts the LAN service (UDP multicast bind on the local address); build stays offline.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jocalsend --version")

    # Skip linux CI test
    # `Error: IOError(Os { code: 2, kind: NotFound, message: \"No such file or directory\" })`
    return if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    begin
      output_log = testpath/"output.log"
      pid = spawn bin/"jocalsend", [:out, :err] => output_log.to_s
      sleep 1
      assert_match "Incoming Transfer Requests", output_log.read
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
