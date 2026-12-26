class QqCli < Formula
  desc "Query and convert configuration formats with jq syntax"
  homepage "https://github.com/JFryy/qq"
  url "https://github.com/JFryy/qq/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "e058799c0ebd3eae46bee483e47a860dddd95c4ee95334e8c9b95108a501dfd2"
  license "MIT"
  head "https://github.com/JFryy/qq.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8c3bccbf2b83b9b1db720d5b825511f8ddfad89108915201bca8e927afb3db61"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8eae04126bf69f256d8ad9239c01d731cd47173123b8328c02784f641b359986"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8eae04126bf69f256d8ad9239c01d731cd47173123b8328c02784f641b359986"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e555ac04ed199464bd2ee45d7a7e2a2d116427f6164559eaba3bf65a6371126c"
    sha256 cellar: :any,                 x86_64_linux:  "79986b9dd01f3b134d3294eaccdf6e3414ed156f390132fc43a869b36efaad8b"
  end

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
