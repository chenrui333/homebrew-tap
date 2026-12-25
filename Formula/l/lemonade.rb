class Lemonade < Formula
  desc "Local AI server for chat, coding, speech and image models"
  homepage "https://lemonade-server.ai/"
  url "https://github.com/lemonade-sdk/lemonade/archive/refs/tags/v2026.52.0.tar.gz"
  sha256 "1a84bf951dab67b3c963e6faea09c035b48f8eaecac2acca0b8b892429e6c63c"
  license "Apache-2.0"
  head "https://github.com/lemonade-sdk/lemonade.git", branch: "main"

  # Upstream also tags release candidates and pull request builds.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "59c84022c06be47af37fff2016d6adcb034052b109de576e3563854224790c9e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "11b7a9e1a736ede02d6a85d0d6daeb66a28fd5754debaa6b29dbf183058eb210"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e6254a08c3440c9fc6041ff6558cd4c5126f917582451fbaa04b116d1611927c"
    sha256 cellar: :any,                 arm64_linux:   "22be5566947164fa2918e645045d406926b657d5a91c26d606912f560ec515d0"
    sha256 cellar: :any,                 x86_64_linux:  "23a2819722da416f78b01e1c68f6f1e8ef58d34f41a10e6c04d74ff07a0fa5bc"
  end

  depends_on "cli11" => :build
  depends_on "cmake" => :build
  depends_on "cpp-httplib" => :build
  depends_on "nlohmann-json" => :build
  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "curl"
  depends_on "libwebsockets"
  depends_on "openssl@4"
  depends_on "zstd"

  uses_from_macos "python" => :build

  on_linux do
    depends_on "libcap"
    depends_on "libdrm"
    depends_on "zlib-ng-compat"
  end

  # The test queries a server started on the loopback interface.
  allow_network_access! :test

  def fetch
    cd "src/web-app" do
      system "npm", "ci", "--ignore-scripts", *std_npm_args(prefix: false)
      rm_r "node_modules"
    end
  end

  def install
    (buildpath/".version").write version.to_s if build.stable?

    if OS.mac?
      # Upstream downloads and links static copies on macOS so that its installer is self-contained.
      inreplace "CMakeLists.txt" do |s|
        s.gsub! 'set(CMAKE_IGNORE_PATH "/opt/homebrew/lib" "/opt/homebrew/include")', ""
        s.gsub!(/^    set\(USE_SYSTEM_(ZSTD|CURL|HTTPLIB|LWS) OFF\)$/, "")
        s.gsub! "if(NOT APPLE)\n    detect_system_httplib", "if(TRUE)\n    detect_system_httplib"
        s.gsub! "if(APPLE)\n    # brotli", "if(FALSE)\n    # brotli"
        s.gsub! "if(APPLE)\n    # === brotli", "if(FALSE)\n    # === brotli"
        s.gsub! "elseif(APPLE)\n        set(OPENSSL_USE_STATIC_LIBS TRUE)", "elseif(APPLE)"
      end
    end

    args = %W[
      -DBUILD_TESTING=OFF
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
      -DOPENSSL_ROOT_DIR=#{formula_opt_prefix("openssl@4")}
    ]
    # Upstream signs macOS release builds with the hardened runtime, which rejects Homebrew libraries.
    args << "-DCMAKE_BUILD_TYPE=MinSizeRel" if OS.mac?

    ENV["npm_config_offline"] = "true"
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, *args
    system "cmake", "--build", "build"

    # The executables look for their resources in their own directory.
    commands = %w[lemonade lemond]
    commands << "lemonade-tray" if OS.mac?
    libexec.install commands.map { |command| buildpath/"build"/command }, "build/resources"
    commands.each { |command| bin.write_exec_script libexec/command }
    man1.install Dir["docs/man/man1/*.1"]
  end

  def caveats
    <<~EOS
      Lemonade downloads inference backends and models at runtime.
      The former lemonade-server-dev command is now lemond (server) and lemonade (client).
    EOS
  end

  service do
    run [opt_bin/"lemond"]
    keep_alive true
    log_path var/"log/lemonade.log"
    error_log_path var/"log/lemonade.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lemonade --version")

    port = free_port
    args = ["--host", "127.0.0.1", "--port", port.to_s]
    output = shell_output("#{bin}/lemonade #{args.join(" ")} status 2>&1", 1)
    assert_match "Could not connect to Lemonade server", output

    # The server hides models that do not fit the machine's memory or hardware.
    (testpath/"lemonade/config.json").write '{"disable_model_filtering": true}'
    log = testpath/"lemond.log"
    with_test_process(bin/"lemond", testpath/"lemonade", *args, "--no-broadcast",
                      out: log.to_s, err: log.to_s) do
      status = ""
      60.times do
        status = `#{bin}/lemonade #{args.join(" ")} status 2>&1`
        break if $CHILD_STATUS.success?

        sleep 1
      end
      assert_match(/Version\s+#{Regexp.escape(version.to_s)}/, status, log.read)
      assert_match "Qwen3-0.6B-GGUF", shell_output("#{bin}/lemonade #{args.join(" ")} list")
    end
  end
end
