class LateSh < Formula
  desc "Terminal clubhouse with chat, games and lofi radio over SSH"
  homepage "https://late.sh"
  url "https://github.com/mpiorowski/late-sh/archive/refs/tags/v0.54.17-cli.tar.gz"
  sha256 "96011aae6b0e1536f378d14e5527ce8b1edb1abc5da10e88c336e07c6d0eda97"
  license "FSL-1.1-MIT"
  head "https://github.com/mpiorowski/late-sh.git", branch: "main"

  # Tags without the `-cli` suffix only deploy the server.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)-cli$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e9f239ffb85265bdd3fc78aea958b87243c66e18bdfdf47aa61ccb88a79774ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e190b6e35afb5e7bc6b3a39a3ce834514bd08ad28568cf02aa610498b22a199f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "597c66cee1f8baab2914b80b2adfd92bc827b23903a50f113befafa4ac4a4019"
    sha256 cellar: :any,                 arm64_linux:   "219605207c3461b61283d189572c9b22e58b86cc10389b502ef1a93bf5db3145"
    sha256 cellar: :any,                 x86_64_linux:  "fe26ed808b0a0e312ca0c6cf9eb21a992d1f62b01ae35dffebd629c9850d5fc7"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "cairo"
    depends_on "gdk-pixbuf"
    depends_on "glib"
    depends_on "glib-networking"
    depends_on "gstreamer"
    depends_on "gtk+3"
    depends_on "libsoup"
    depends_on "webkitgtk"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # This only selects the mold linker and settings for Windows and tests.
    rm ".cargo/config.toml"

    # The LiveKit SDK for voice chat and live streams downloads a prebuilt WebRTC library.
    # Use the code for platforms without the SDK. The dependency stays for Windows to keep Cargo.lock valid.
    inreplace "late-cli/Cargo.toml", "livekit.workspace = true\n", <<~TOML

      [target.'cfg(target_os = "windows")'.dependencies]
      livekit.workspace = true
    TOML
    inreplace %w[late-cli/src/stream_view.rs late-cli/src/voice.rs],
              'target_os = "linux", target_os = "macos", target_os = "windows"', 'target_os = "windows"'
    # Tell the server that this client has neither feature.
    inreplace "late-cli/src/ws.rs" do |s|
      s.gsub! '"youtube", "voice", "open_url"', '"youtube", "open_url"'
      s.gsub! "if video::can_play_streams(", 'if cfg!(target_os = "windows") && video::can_play_streams('
    end

    ENV["LATE_CLI_VERSION"] = build.head? ? version.to_s : "v#{version}-cli"
    system "cargo", "install", *std_cargo_args(root: libexec, path: "late-cli")
    # On Linux, `late` starts this helper from its own directory to play YouTube videos.
    system "cargo", "install", *std_cargo_args(root: libexec, path: "late-webview") if OS.linux?

    # The update check offers to overwrite the installed binary.
    (bin/"late").write_env_script libexec/"bin/late", LATE_NO_UPDATE_CHECK: "1"
  end

  def caveats
    <<~EOS
      Voice chat and live streams are not available in this build,
      because they need a prebuilt WebRTC library.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/late --version")
    assert_match "webview pair token was empty", pipe_output("#{bin}/late webview-pair 2>&1", "\n", 1)

    # Stand in for `ssh`: accept the connection, then refuse the session.
    (testpath/"fake-ssh").write <<~SH
      #!/bin/sh
      echo "$@" >> "#{testpath}/ssh.log"
      [ "$1" = "-M" ] && exec touch "$3"
      echo "no taps left" >&2
      exit 1
    SH
    chmod "+x", "fake-ssh"
    (testpath/"late.toml").write <<~TOML
      ssh-mode = "openssh"
      ssh-target = "clubhouse.invalid"
      ssh-port = 2222
      ssh-user = "brewer"
    TOML

    output = shell_output("#{bin}/late --config late.toml --ssh-bin #{testpath}/fake-ssh 2>&1", 1)
    assert_match "no taps left", output
    assert_match "-p 2222 -l brewer clubhouse.invalid", (testpath/"ssh.log").read
  end
end
