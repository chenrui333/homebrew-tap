class ArduinoLanguageServer < Formula
  desc "Language server for Arduino development"
  homepage "https://github.com/arduino/arduino-language-server"
  url "https://github.com/arduino/arduino-language-server/archive/refs/tags/0.7.7.tar.gz"
  sha256 "ac9e63e3bd971ba85cdd33e19d736effde804114156b4bf3c0a969ba2d7395c3"
  license "AGPL-3.0-only"
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0fa3f1c2c57bc54fd8ee84b44771ef57eb98cb6e04eaf590b30b6b84d3f97e77"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6bd6cfb44d51f9384d9201d56455b238cda663fcfe016d866d8e9c40e6302c30"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6bd6cfb44d51f9384d9201d56455b238cda663fcfe016d866d8e9c40e6302c30"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "02a517d3926e8fe82ff00534357bc3f46fc6e86255029a27a28e3d8b49591186"
    sha256 cellar: :any,                 x86_64_linux:  "c5dd4bfa4ed2f9406a90185a5c9435f1eac3a5190637df35076d3cd4c4ae4fca"
  end

  depends_on "go" => :build
  depends_on "arduino-cli"

  uses_from_macos "llvm"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/arduino/arduino-language-server/version.versionString=#{version}
      -X github.com/arduino/arduino-language-server/version.commit=#{tap.user}
      -X github.com/arduino/arduino-language-server/version.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    arduino_config = testpath/"arduino-cli.yaml"
    arduino_config.write <<~YAML
      directories:
        data: #{testpath}/arduino_data
    YAML
    ENV["ARDUINO_CLI_CONFIG"] = arduino_config

    # `processId` is required: without it, the server never answers.
    request = JSON.generate(
      jsonrpc: "2.0", id: 1, method: "initialize",
      params: { processId: nil, rootUri: "file://#{testpath}", capabilities: {} }
    )
    arduino_cli_exe = formula_opt_bin("arduino-cli")/"arduino-cli"
    server = IO.popen([bin/"arduino-language-server", "-cli", arduino_cli_exe, "-cli-config", arduino_config]
                      .map(&:to_s), "r+")
    begin
      # Keep stdin open until the reply: the server can hang when it closes during startup.
      server.write "Content-Length: #{request.bytesize}\r\n\r\n#{request}"
      length = server.gets("\r\n\r\n")[/Content-Length: (\d+)/i, 1].to_i
      info = JSON.parse(server.read(length)).dig("result", "serverInfo")
    ensure
      Process.kill "KILL", server.pid
      server.close
    end
    assert_equal({ "name" => "arduino-language-server", "version" => version.to_s }, info)
  end
end
