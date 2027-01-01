class Graphjin < Formula
  desc "AI agent for your databases, APIs, files and code"
  homepage "https://deeporg.io/"
  url "https://github.com/dosco/deeporg/archive/refs/tags/v4.0.20.tar.gz"
  sha256 "bffd13970440fb205da51d0af1c06c9bcd7aa7fcb38da917f394060d73398f12"
  license "Apache-2.0"
  revision 1
  head "https://github.com/dosco/deeporg.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d4fd51ecad564890b1ca9b84a242f047096ed9e4b798b79471958c6105c7bf28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c8d587b32b724d606d25a3db6ff0e212f61f8a6e08706c63cc3b12cfbaceeb0e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e73a44287ce857db43f74d35aa131d9c163e73bd7d5f21891e1cc85a458a56da"
    sha256 cellar: :any,                 arm64_linux:   "cbe70fc12d33dd48456b9de0b92af236fdeca7bdb325d127e9a77f5b7f1d8714"
    sha256 cellar: :any,                 x86_64_linux:  "7ec8e40b3831fec263e8974a00d0d397b8eda1da2364f61cccfd1debfb3094c8"
  end

  depends_on "go" => :build

  # The test reaches the server over a loopback HTTP socket.
  allow_network_access! :test

  def fetch
    cd "cmd" do
      system "go", "mod", "download"
    end
  end

  def install
    # Code indexing and the DuckDB backend need cgo.
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = %W[
      -s -w
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
      -X github.com/dosco/graphjin/serv/v4.version=#{version}
    ]

    cd "cmd" do
      system "go", "build", *std_go_args(ldflags:, output: bin/"deeporg")
    end

    # Upstream keeps the old command name as a link.
    bin.install_symlink "deeporg" => "graphjin"
    generate_completions_from_executable(bin/"deeporg", shell_parameter_format: :cobra)
  end

  def caveats
    <<~EOS
      GraphJin is now called DeepORG. The command is `deeporg`, and `graphjin` still works.

      Version 4 does not read version 3 project files or databases, and there is no
      automatic migration. Keep your version 3 files and start with a new store.
      The server needs a DEEPORG_SECRET_KEY of at least 32 characters. Create it once
      with `openssl rand -hex 32` and use the same key on every start.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deeporg version")
    assert_match version.to_s, shell_output("#{bin}/graphjin version")

    # Save settings in a new encrypted store and read them back. The password must stay hidden.
    ENV["DEEPORG_SECRET_KEY"] = "homebrew-test-key-with-32-characters"
    ENV["DEEPORG_STORE"] = testpath/"store/store.db"
    mkdir "store"
    touch "store/store.db"
    settings = <<~YAML
      sources:
        - name: shop
          kind: database
          type: postgres
          host: localhost
          dbname: shop
          user: brew
          password: hidden-password
    YAML
    pipe_output("#{bin}/deeporg config apply", settings, 0)

    output = shell_output("#{bin}/graphjin config export")
    assert_match "name: shop", output
    assert_match "gjsecret://", output
    refute_match "hidden-password", output

    ENV["DEEPORG_SECRET_KEY"] = "another-test-key-with-32-characters"
    assert_match "different one", shell_output("#{bin}/deeporg config export 2>&1", 1)

    # Index a source folder, which fails in a build without cgo.
    (testpath/"src/marker.go").write <<~GO
      package brew

      func HomebrewMarker() int { return 42 }
    GO
    port = free_port
    log = testpath/"server.log"
    mkdir "code"
    touch "code/store.db"
    ENV["DEEPORG_STORE"] = testpath/"code/store.db"
    ENV["DEEPORG_LISTEN"] = "127.0.0.1:#{port}"
    settings = <<~YAML
      sources:
        - name: source
          kind: code
          path: #{testpath}/src
    YAML
    pipe_output("#{bin}/deeporg config apply", settings, 0)

    pid = spawn bin/"deeporg", "serve", [:out, :err] => log.to_s
    begin
      shell_output("curl --silent --retry 30 --retry-delay 1 --retry-connrefused http://127.0.0.1:#{port}/health")
      index = testpath.glob("code/codesql/source-*.sqlite*").map(&:binread).join
      assert_match "HomebrewMarker", index, log.read
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
