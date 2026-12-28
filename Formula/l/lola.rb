class Lola < Formula
  desc "Programming language meant to be embedded into games"
  homepage "https://lola.random-projects.net/"
  url "https://github.com/ikskuh/LoLa/archive/fddcc3a04e759fa8a1f639eb5f86041a40dcb231.tar.gz" # for zig 0.13.0
  version "0.1"
  sha256 "ae996b9ca3137537dabe42926f61e1fa88a73315dab4c9b6d4469d1eeb242430"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cb551050e25b29b688be1e61e1ac84b5b59037f5fbf89798270024458596c0de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cfde6fdd382024343552b07236fb9423f357d86e5ab30ecf82e758ff206f2e0d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "a233f03334a29fa14ab93ab3f73326a537662a39b8058067b704eff732058475"
  end

  depends_on "zig@0.13" => :build

  deny_network_access!

  def fetch
    configure_zig_sdk
    system "zig", "build", "--fetch"
  end

  def install
    configure_zig_sdk
    system "zig", "build", *std_zig_args(release_mode: :safe)

    # The build also installs a WebAssembly module and a benchmark helper.
    rm [bin/"benchmark-render", bin/"lola.wasm"]
  end

  def configure_zig_sdk
    on_macos do
      developer_dir = buildpath/"CommandLineTools"
      (developer_dir/"SDKs").mkpath
      (developer_dir/"usr").make_symlink "#{MacOS::CLT::PKG_PATH}/usr" unless (developer_dir/"usr").exist?
      ENV["DEVELOPER_DIR"] = developer_dir.to_s
      ENV["HOMEBREW_DEVELOPER_DIR"] = developer_dir.to_s
    end
  end

  test do
    (testpath/"test.lola").write <<~EOS
      var list = [ "Hello", "World" ];
      for(text in list) {
        Print(text);
      }
    EOS

    assert_match <<~EOS, shell_output("#{bin}/lola run #{testpath}/test.lola")
      Hello
      World
    EOS
  end
end
