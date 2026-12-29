class Sipnab < Formula
  desc "SIP and RTP capture, analysis and security tool"
  homepage "https://sipnab.com/"
  url "https://github.com/NormB/sipnab/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "09af9d3d4f7b9e4c875a6258870b1245f4e0177431ccf51009eee2ce5ec9e57a"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/NormB/sipnab.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ec542f3c84939a934c9b1f6ae26153f80f7797d9ca79fb9af536bc852747bba5"
    sha256 cellar: :any, arm64_tahoe:   "d2d4061b5164b133aa88b05e928a133455a30d42b5cadbcee2baef8cd5302feb"
    sha256 cellar: :any, arm64_sequoia: "72729f66963a577da7bc8fd1ba02c4f2ea260de6beca50f3cac1b1d4978702ff"
    sha256 cellar: :any, arm64_linux:   "f9b62a4b38e4482c1a52331929d68bfd70f2b1388c8b3296def3cede2081c5dd"
    sha256 cellar: :any, x86_64_linux:  "48704122b728f91acc2ec58e85cfc48f2b498e8aff70a3518934790771874a24"
  end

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
