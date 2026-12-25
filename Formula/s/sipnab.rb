class Sipnab < Formula
  desc "SIP and RTP capture, analysis and security tool"
  homepage "https://sipnab.com/"
  url "https://github.com/NormB/sipnab/archive/refs/tags/v0.5.304.tar.gz"
  sha256 "8362ef18d261219ef3444224ab4bfc856cf20856b657cca208019c43104af347"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/NormB/sipnab.git", branch: "main"

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "libpcap"

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Load the audio playback plugin from Homebrew's prefix.
    inreplace "src/rtp/playback.rs", "PathBuf::from(\"/usr/lib/sipnab\")", "PathBuf::from(\"#{opt_lib}/sipnab\")"

    system "cargo", "install", "--bin=sipnab", *std_cargo_args(features: "full")
    system "cargo", "build", "--lib", "--package=sipnab-audio", "--release", "--locked", "--offline"
    (lib/"sipnab").install "target/release/#{shared_library("libsipnab_audio")}"

    man1.install "man/sipnab.1"
    generate_completions_from_executable(bin/"sipnab", "--completions")
    pkgshare.install "tests/pcap-samples/sip-problem-call.pcap"
  end

  def caveats
    <<~EOS
      Capturing live traffic needs elevated privileges, for example:
        sudo sipnab -d <interface>
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sipnab --version")
    assert_path_exists lib/"sipnab"/shared_library("libsipnab_audio")

    capture = pkgshare/"sip-problem-call.pcap"
    output = shell_output("#{bin}/sipnab -N -I #{capture} --problems --report --no-cli-print")
    assert_match(/^busy-3a2b1c@192\.0\.2\.30\s+carol\s+dave\s+Failed\s+486/, output)
    assert_match(/^notfound-1b2c3d@203\.0\.113\.30\s+grace\s+heidi\s+Failed\s+404/, output)
  end
end
