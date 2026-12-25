class QqCli < Formula
  desc "Query and convert configuration formats with jq syntax"
  homepage "https://github.com/JFryy/qq"
  url "https://github.com/JFryy/qq/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "e058799c0ebd3eae46bee483e47a860dddd95c4ee95334e8c9b95108a501dfd2"
  license "MIT"
  head "https://github.com/JFryy/qq.git", branch: "main"

  depends_on "go" => :build

  conflicts_with "qqqa", because: "both install `qq` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X github.com/JFryy/qq/cli.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"qq")

    generate_completions_from_executable(bin/"qq", "--completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/qq --version")

    (testpath/"app.toml").write <<~TOML
      [server]
      host = "localhost"
      port = 8080
    TOML
    output = shell_output("#{bin}/qq .server app.toml --output json --monochrome-output")
    assert_equal({ "host" => "localhost", "port" => 8080 }, JSON.parse(output))
  end
end
