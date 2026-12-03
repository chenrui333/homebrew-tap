class HarViewer < Formula
  desc "Terminal UI for inspecting HAR files"
  homepage "https://github.com/nassendelft/har-viewer"
  url "https://github.com/nassendelft/har-viewer/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "aefa9ee0d4b1747a8aeb8d96b9c68c4e03c6847422a05fb42215fc11cf43f542"
  license "GPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "019b4540a853538f99aa2de93f65c2ac742974db707f8fec43f225c343b316f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3c89e558c42e8f3e2b8db5431556f2f3a56a07748a6f5ce2bfd1f06df0df6bcd"
    sha256 cellar: :any,                 x86_64_linux:  "eda931adbb3a08c2b4a15f271111fddf366f6f4dd8434c225cfb04202b8c92e9"
  end

  depends_on "cmake" => :build
  depends_on "openjdk@17" => :build

  on_linux do
    depends_on arch: :x86_64
    depends_on "gcc"
  end

  resource "ftxui" do
    url "https://github.com/ArthurSonzogni/FTXUI/archive/c6be538bc442b59e3a533b0fc48f72e0d5b70307.tar.gz"
    sha256 "6e5c2b4e2d1afca978dcf6e597dcf489f70cc4893c70b01041c8b513e3b48e23"
  end

  # Gradle opens a loopback UDP socket for file locking even with --offline and downloads the Kotlin/Native toolchain.
  allow_network_access! :build

  def install
    ENV["GRADLE_USER_HOME"] = buildpath/".gradle"
    ENV["JAVA_HOME"] = formula_opt_prefix("openjdk@17")
    ENV["KONAN_DATA_DIR"] = buildpath/".konan"

    resource("ftxui").stage buildpath/"vendor/ftxui"

    inreplace "app/build.gradle.kts",
              '"macosArm64" -> macosArm64()',
              %Q("macosArm64" -> macosArm64()\n        "macosX64" -> macosX64())
    inreplace "ftxui-kt/build.gradle.kts",
              '"macosArm64" -> macosArm64()',
              %Q("macosArm64" -> macosArm64()\n        "macosX64" -> macosX64())

    if OS.linux?
      gcc_major = Formula["gcc"].version.major
      gcc = formula_opt_bin("gcc")/"gcc-#{gcc_major}"
      libstdcxx = Pathname.new(Utils.safe_popen_read(gcc.to_s, "-print-file-name=libstdc++.so").chomp).realpath
      linker_opts = [
        "--allow-shlib-undefined",
        "--no-as-needed",
        libstdcxx.to_s,
        "--as-needed",
        "-rpath",
        libstdcxx.dirname.to_s,
        "-lm",
      ]
      inreplace "app/build.gradle.kts",
                '"/usr/lib/gcc/x86_64-linux-gnu/11/libstdc++.a", "-lm"',
                linker_opts.map { |opt| %Q("#{opt}") }.join(", ")
      inreplace "ftxui-kt/src/nativeInterop/cinterop/ftxui_c.def",
                "/usr/lib/gcc/x86_64-linux-gnu/11/libstdc++.a -lm", linker_opts.join(" ")
    end

    target = if OS.mac?
      Hardware::CPU.arm? ? "macosArm64" : "macosX64"
    else
      "linuxX64"
    end

    gradle_target = target.sub(/\A./, &:upcase)
    system "./gradlew", ":app:linkReleaseExecutable#{gradle_target}", "--no-daemon"
    bin.install "app/build/bin/#{target}/releaseExecutable/app.kexe" => "har-view"
  end

  test do
    assert_match "Usage: har-viewer <file.har>", shell_output("#{bin}/har-view")

    (testpath/"empty.har").write <<~JSON
      {
        "log": {
          "version": "1.2",
          "creator": {
            "name": "homebrew-test",
            "version": "1.0"
          },
          "entries": []
        }
      }
    JSON
    assert_match "No entries found in HAR file.", shell_output("#{bin}/har-view #{testpath}/empty.har")
  end
end
