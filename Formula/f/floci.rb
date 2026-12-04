class Floci < Formula
  desc "Open-source local AWS emulator"
  homepage "https://github.com/floci-io/floci"
  url "https://github.com/floci-io/floci/archive/refs/tags/2.6.0.tar.gz"
  sha256 "39efe3046709c8c824a31fb931576fb9c8d6e887e27680783bbda484a7c9e9bc"
  license "MIT"
  head "https://github.com/floci-io/floci.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e575d52029a7239f0126059bd1bd9bd72da3136c51080278ebb6649ab5d19a58"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3107896afbd919a99920c7d011e9f49aacf606a1924b61167a8e93392dc5f5c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3107896afbd919a99920c7d011e9f49aacf606a1924b61167a8e93392dc5f5c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a13b8d8ffa3dfb18c8346a04f370539ba2d2c15614fba295be14de3dd0f2da4c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "a13b8d8ffa3dfb18c8346a04f370539ba2d2c15614fba295be14de3dd0f2da4c"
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

    system formula_opt_bin("maven")/"mvn", "--batch-mode", "--settings", "homebrew-settings.xml",
           "-DskipTests", "package"
  end

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("25")

    (var/"floci/data").mkpath

    # Reuse the fetch settings so offline resolution accepts artifacts recorded from the mirror.
    system formula_opt_bin("maven")/"mvn", "--batch-mode", "--offline", "--settings", "homebrew-settings.xml",
           "-DskipTests", "package"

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
