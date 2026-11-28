class Sonarqube < Formula
  desc "Manage code quality"
  homepage "https://www.sonarsource.com/products/sonarqube/"
  url "https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-26.11.0.134175.zip"
  sha256 "bc18bf0f9faed6d27c9668a89ab86c84b22edeccb1050fbebb9d323bd506e7dc"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://github.com/SonarSource/sonarqube"
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c1b935e8600bcc93bc06b8d1bfb85c9dc77e7c70d20d999314a741bbfa61057b"
    sha256 cellar: :any,                 arm64_tahoe:   "7ff207c3f0d9804a5ac23b492c787e9ded737435e438b634c34df815949ca909"
    sha256 cellar: :any,                 arm64_sequoia: "7ff207c3f0d9804a5ac23b492c787e9ded737435e438b634c34df815949ca909"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d4b75549fbfdc454dc1ae27584b542c38b24ef9d5c30ed8774ed56ee18587f7b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b4e038e793b966e7153cb1978992eedb703065372922ca45384d5a2e9bfa60bd"
  end

  depends_on "openjdk@21"

  preserve_rpath

  deny_network_access!

  def install
    inreplace "conf/sonar.properties" do |s|
      # Write log/data/temp files outside of installation directory
      s.sub!(/^#sonar\.path\.data=.*/, "sonar.path.data=#{var}/sonarqube/data")
      s.sub!(/^#sonar\.path\.logs=.*/, "sonar.path.logs=#{var}/sonarqube/logs")
      s.sub!(/^#sonar\.path\.temp=.*/, "sonar.path.temp=#{var}/sonarqube/temp")
    end

    libexec.install Dir["*"]
    (libexec/"extensions/downloads").mkpath

    env = Language::Java.overridable_java_home_env("21")
    env["PATH"] = "$JAVA_HOME/bin:$PATH"
    env["PIDDIR"] = var/"run"
    platform = OS.mac? ? "macosx-universal-64" : "linux-x86-64"
    (bin/"sonar").write_env_script libexec/"bin"/platform/"sonar.sh", env

    # remove non-native architecture pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : "aarch64"
    (libexec/"elasticsearch/lib/platform").glob("*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}"
    end
    # SonarQube invokes the Java launcher directly, not the standalone native wrapper.
    rm libexec/"elasticsearch/lib/tools/server-launcher/server-launcher"

    if OS.mac?
      libexec.glob("elasticsearch/lib/platform/darwin-*/libvec.dylib").each do |dylib|
        MachO::Tools.change_dylib_id(dylib, "@rpath/libvec.dylib")
      end
    end
  end

  post_install_steps do
    mkdir_p "run", base: :var
    mkdir_p "sonarqube/logs", base: :var
  end

  def caveats
    <<~EOS
      Data: #{var}/sonarqube/data
      Logs: #{var}/sonarqube/logs
      Temp: #{var}/sonarqube/temp
    EOS
  end

  service do
    run [opt_bin/"sonar", "console"]
    keep_alive true
  end

  test do
    ENV["SONAR_PATH_DATA"] = testpath/"data"
    ENV["SONAR_PATH_LOGS"] = testpath/"logs"
    ENV["SONAR_PATH_TEMP"] = testpath/"temp"
    ENV["SONAR_TELEMETRY_ENABLE"] = "false"

    # Sonar uses `ps | grep` to verify server is running, but output is truncated to COLUMNS
    # See https://github.com/Homebrew/homebrew-core/pull/133887#issuecomment-1679907729
    ENV.delete "COLUMNS"

    assert_match(/SonarQube.* is not running/, shell_output("#{bin}/sonar status", 1))
  end
end
