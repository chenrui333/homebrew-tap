class Floci < Formula
  desc "Open-source local AWS emulator"
  homepage "https://github.com/floci-io/floci"
  url "https://github.com/floci-io/floci/archive/refs/tags/2.8.0.tar.gz"
  sha256 "359448e7af463bff61f8d39b1417d5524250be596fcff53b0b16fd126c758ee7"
  license "MIT"
  head "https://github.com/floci-io/floci.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cccf96999630ce7fff2689054c3fa471d260bb9a7858c28df8751eaf99f8e7b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "02103f39c1fb4dc48828b160dbb1244ad76cd25deb6f8eef7ad26ca1fd9737a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "02103f39c1fb4dc48828b160dbb1244ad76cd25deb6f8eef7ad26ca1fd9737a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6f66c01aa7107f60429f3850b30ec69b33add83317706405c39c7c16a78806ec"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6f66c01aa7107f60429f3850b30ec69b33add83317706405c39c7c16a78806ec"
  end

  depends_on "maven" => :build
  depends_on "openjdk@25"

  # The test starts the emulator on a loopback port and queries its health endpoint.
  allow_network_access! :test

  def fetch
    ENV["JAVA_HOME"] = Language::Java.java_home("25")

    # Maven Central throttles shared CI egress addresses with HTTP 429, so resolve through
    # Google's Maven Central mirror first; Central itself remains the fallback repository.
    (buildpath/"homebrew-settings.xml").write <<~XML
      <settings>
        <profiles>
          <profile>
            <id>central-mirror</id>
            <repositories>
              <repository>
                <id>google-maven-central</id>
                <url>https://maven-central.storage-download.googleapis.com/maven2/</url>
                <snapshots><enabled>false</enabled></snapshots>
              </repository>
            </repositories>
            <pluginRepositories>
              <pluginRepository>
                <id>google-maven-central</id>
                <url>https://maven-central.storage-download.googleapis.com/maven2/</url>
                <snapshots><enabled>false</enabled></snapshots>
              </pluginRepository>
            </pluginRepositories>
          </profile>
        </profiles>
        <activeProfiles>
          <activeProfile>central-mirror</activeProfile>
        </activeProfiles>
      </settings>
    XML

    # Do not even compile the tests: they are larger than the program and need more memory.
    system formula_opt_bin("maven")/"mvn", "--batch-mode", "--settings", "homebrew-settings.xml",
           "-Dmaven.test.skip=true", "package"
  end

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("25")

    (var/"floci/data").mkpath

    # Reuse the fetch settings so offline resolution accepts artifacts recorded from the mirror.
    system formula_opt_bin("maven")/"mvn", "--batch-mode", "--offline", "--settings", "homebrew-settings.xml",
           "-Dmaven.test.skip=true", "package"

    libexec.install Dir["target/quarkus-app/*"]
    java_home = Language::Java.overridable_java_home_env("25")[:JAVA_HOME]
    (bin/"floci").write <<~SH
      #!/bin/bash
      export FLOCI_VERSION="#{version}"
      export JAVA_HOME="#{java_home}"
      exec "${JAVA_HOME}/bin/java" ${JAVA_OPTS:-} -jar "#{libexec}/quarkus-run.jar" "$@"
    SH
  end

  service do
    run [opt_bin/"floci"]
    keep_alive true
    working_dir var/"floci"
    log_path var/"log/floci.log"
    error_log_path var/"log/floci.log"
    environment_variables FLOCI_BASE_URL:                "http://localhost:4566",
                          FLOCI_STORAGE_MODE:            "persistent",
                          FLOCI_STORAGE_PERSISTENT_PATH: var/"floci/data",
                          QUARKUS_HTTP_PORT:             "4566"
  end

  test do
    port = free_port
    data_dir = testpath/"data"
    log = testpath/"floci.log"

    pid = spawn({ "FLOCI_BASE_URL"                => "http://127.0.0.1:#{port}",
                  "FLOCI_STORAGE_MODE"            => "persistent",
                  "FLOCI_STORAGE_PERSISTENT_PATH" => data_dir.to_s,
                  "QUARKUS_HTTP_PORT"             => port.to_s },
                bin/"floci",
                [:out, :err] => log.to_s)

    begin
      started = false
      60.times do
        started = quiet_system "curl", "-fsS", "http://127.0.0.1:#{port}/_floci/health"
        break if started

        sleep 1
      end
      unless started
        assert_path_exists log
        flunk log.read
      end

      output = shell_output("curl -fsS http://127.0.0.1:#{port}/_floci/health")
      assert_match "\"edition\":\"community\"", output
      assert_match "\"original_edition\":\"floci-always-free\"", output
      assert_match "\"version\":\"#{version}\"", output
      assert_match "\"s3\":\"running\"", output
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
