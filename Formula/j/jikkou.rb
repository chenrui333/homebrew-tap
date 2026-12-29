class Jikkou < Formula
  desc "Resource as code framework for Apache Kafka"
  homepage "https://www.jikkou.io/"
  url "https://github.com/streamthoughts/jikkou/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "3f3f860969ff7161fff41e795c6a0c62e03edc2c48d816b2375b9d0b8880cec6"
  license "Apache-2.0"
  head "https://github.com/streamthoughts/jikkou.git", branch: "main"

  # Upstream also tags `early-access` builds.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0fc26364179b0890721acce2104541dab69b2ac56f896404639d2566fd80ebc2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a3b4f9b14e28d0c4e14f32a088eb4fd6c05be30ecf1d1c0ca0ad32d7d6393f40"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a3b4f9b14e28d0c4e14f32a088eb4fd6c05be30ecf1d1c0ca0ad32d7d6393f40"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "7a4f1b6eed0aadb6a63a0f2be4aacf1247704ab5d071f11f791fb1dd219b7d37"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7a4f1b6eed0aadb6a63a0f2be4aacf1247704ab5d071f11f791fb1dd219b7d37"
  end

  depends_on "maven" => :build
  # Lombok in v1.0.0 fails under JDK 27 (javac EndPosTable ExceptionInInitializerError).
  depends_on "openjdk@25"

  # Maven/Quarkus resolves plugins and deployment artifacts during packaging; go-offline does not cover them.
  allow_network_access! :build

  def install
    ENV["JAVA_HOME"] = formula_opt_prefix("openjdk@25")
    ENV.prepend_path "PATH", formula_opt_bin("openjdk@25")

    system "mvn", "-ntp", "-B", "-pl", "cli", "-am", "package", "-DskipTests"

    libexec.install "cli/target/jikkou-cli-#{version}-runner.jar" => "jikkou.jar"
    bin.write_jar_script libexec/"jikkou.jar", "jikkou", java_version: "25"

    bash_completion.install "jikkou_completion" => "jikkou"
  end

  test do
    output = shell_output("#{bin}/jikkou --version")
    assert_match "Jikkou version \"#{version}\"", output

    completion = shell_output("#{bin}/jikkou generate-completion")
    assert_match "_picocli_jikkou", completion
  end
end
