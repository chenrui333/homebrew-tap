class Tgt < Formula
  desc "TUI client for Telegram"
  homepage "https://github.com/FedericoBruzzone/tgt"
  url "https://github.com/FedericoBruzzone/tgt/archive/refs/tags/v1.0.0-rc1.tar.gz"
  sha256 "9c57cfe627bb037257a9f21cf3bb1f1219f019955870e7a1212fd7f7a70dfac6"
  license all_of: [
    "BSL-1.0", # TDLib
    any_of: ["Apache-2.0", "MIT"],
  ]
  head "https://github.com/FedericoBruzzone/tgt.git", branch: "main"

  # Upstream marks 1.0.0-rc1 as the latest release. The older 1.0.0 uses a TDLib that Telegram no longer accepts.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-rc\d+)?)$/i)
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ace0517fed0e66da6467238744d2c531f3799da82c7e860a9d7616a279234e14"
    sha256 cellar: :any, arm64_tahoe:   "6f48dcd8addcfb1fed4c4872a9706171cc8bc558d1559c9b7c0d093cc5d7ebe1"
    sha256 cellar: :any, arm64_sequoia: "2f4a46f821eca5f47f4413522afdbf2abd6616a6f0dbc018f97e424790a8b3e8"
    sha256 cellar: :any, arm64_linux:   "f63b4adbf5a24103be2ef9fa52c6ee0f202f67e13941ed120b244f4ab0dea7d6"
    sha256 cellar: :any, x86_64_linux:  "53d232e7e7d81c116f2686c940165e730b32f688f9fdee41faee78d1dc1c0149"
  end

  depends_on "cmake" => :build
  depends_on "gperf" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@3"
  depends_on "opus"

  on_linux do
    depends_on "alsa-lib"
    depends_on "zlib-ng-compat"
  end

  # tdlib-rs 1.4.0 is generated from the API of the parent of this TDLib commit and does not work with
  # other versions. This commit only adds a cast that macOS needs to compile it.
  resource "tdlib" do
    url "https://github.com/tdlib/td/archive/6d509061574d684117f74133056aa43df89022fc.tar.gz"
    version "1.8.61"
    sha256 "72ec4d4a0a575a7e836941cc6a7e70c5c770aea4a782739f7c803625b9c04722"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    resource("tdlib").stage do
      args = %W[
        -DCMAKE_INSTALL_NAME_DIR=#{libexec}/lib
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5
        -DOPENSSL_ROOT_DIR=#{formula_opt_prefix("openssl@3")}
      ]
      system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args(install_prefix: libexec)
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end

    # The default features download a prebuilt TDLib.
    ENV.prepend_path "PKG_CONFIG_PATH", libexec/"lib/pkgconfig"
    ENV.append_to_rustflags "-C link-arg=-Wl,-rpath,#{libexec}/lib"
    features = %w[pkg-config rodio voice-message]
    system "cargo", "install", "--no-default-features", *std_cargo_args(root: libexec, features:)
    bin.install_symlink libexec/"bin/tgt"

    # Only the shared TDLib library is needed at runtime.
    rm_r [libexec/"include", libexec/"lib/cmake", libexec/"lib/pkgconfig", *libexec.glob("lib/*.a")]
  end

  def caveats
    <<~EOS
      tgt needs your own Telegram API credentials. The example ones it comes with are
      blocked for many users (API_ID_PUBLISHED_FLOOD).

      Create credentials at https://my.telegram.org, run `tgt init-config`, and set
      api_id and api_hash in the telegram.toml file in the directory it prints.
    EOS
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.major_minor_patch.to_s, shell_output("#{bin}/tgt --version")

    assert_match "Config initialized at", shell_output("#{bin}/tgt init-config")

    # Credentials must survive, unless the user asks for the defaults.
    config = testpath.glob("**/tgt/config/telegram.toml", File::FNM_DOTMATCH).first
    config.append_lines "# homebrew"
    system bin/"tgt", "init-config"
    assert_match "# homebrew", config.read
    system bin/"tgt", "init-config", "--force"
    refute_match "# homebrew", config.read

    # TDLib creates its database and asks for an account before it connects.
    output = +""
    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
                          "stty rows 40 cols 120; exec #{bin}/tgt")
    begin
      Timeout.timeout(60) do
        output << r.readpartial(4096) until output.include?("Enter your phone number")
      end
    rescue EOFError, Errno::EIO, Timeout::Error
      nil
    ensure
      Process.kill "KILL", pid
      r.close
      w.close
      Process.wait pid
    end
    assert_match "Enter your phone number", output
    refute_empty testpath.glob("**/td.binlog", File::FNM_DOTMATCH)
  end
end
