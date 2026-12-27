class Gomuks < Formula
  desc "Matrix client with web and terminal frontends"
  homepage "https://github.com/gomuks/gomuks"
  url "https://github.com/gomuks/gomuks/archive/refs/tags/v0.2612.0.tar.gz"
  sha256 "f2c9f8eea68e7a0024f82a816ee21c482c6192372e0981eac7578f79d49b4988"
  license all_of: [
    "AGPL-3.0-or-later",
    "GPL-3.0-or-later", # go-blurhash and mauflag
    "LGPL-3.0-or-later", # libde265 in goheif
  ]
  revision 1
  head "https://github.com/gomuks/gomuks.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "962d4a6b3f221bf45a81aa96de19a12592c9a09551eff88550403a671e232669"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a8736c9288b2351d6e1cc493baec2a58947df05bf9f958fc586ba299db41d608"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "871f28da2bf71753913f5c3137dcca374c8685b62e590f9e75ff43a6cd71f589"
    sha256 cellar: :any,                 arm64_linux:   "1334edc0f73d1e92e483a775d98848d852b5c30a68b2f21a4d014883abfb97c0"
    sha256 cellar: :any,                 x86_64_linux:  "a7dfac4533a22405e4740db7aa825beba615d176b502399d0fb76b988a55edaa"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  # The test requests the embedded web frontend from a loopback server.
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    cd "web" do
      system "npm", "ci", "--include=dev", "--ignore-scripts"
    end
  end

  def install
    # Upstream only accepts a release tag here, so leave it empty for HEAD builds.
    tag = "v#{version}" if build.stable?
    commit = build.head? ? Utils.git_head : tap.user
    ldflags = %W[
      -X go.mau.fi/gomuks/version.Tag=#{tag}
      -X go.mau.fi/gomuks/version.Commit=#{commit}
      -X go.mau.fi/gomuks/version.BuildTime=#{time.iso8601}
    ]

    with_env(GOOS: "js", GOARCH: "wasm", CGO_ENABLED: "0") do
      wasm = buildpath/"web/src/api/wasm/_gomuks.wasm"
      system "go", "build", *std_go_args(output: wasm, ldflags:, tags: "sqlite_fts5"), "./cmd/wasmuks"
    end

    cd "web" do
      system "./export-go-data.sh"
      system "npm", "run", "build"
    end

    # The SQLite, WebP and HEIF bindings require cgo, which Homebrew disables on Linux ARM.
    if OS.linux? && Hardware::CPU.arm?
      ENV["CGO_ENABLED"] = "1"
      # Workaround to avoid patchelf corruption when cgo is required
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    system "go", "build", *std_go_args(ldflags:, tags: "sqlite_fts5"), "./cmd/gomuks"
    system "go", "build", *std_go_args(output: bin/"gomuks-terminal", ldflags:), "./cmd/gomuks-terminal"

    # The licenses of these linked modules require shipping their terms or notices.
    {
      "github.com/buckket/go-blurhash"   => %w[LICENSE],
      "github.com/coreos/go-systemd/v22" => %w[LICENSE NOTICE],
      "go.mau.fi/goheif"                 => %w[LICENSE libde265/libde265/COPYING],
      "gopkg.in/yaml.v3"                 => %w[LICENSE NOTICE],
      "maunium.net/go/mauflag"           => %w[LICENSE],
    }.each do |mod, files|
      source = Utils.safe_popen_read("go", "list", "-m", "-f", "{{.Dir}}", mod).chomp
      (doc/"licenses"/mod).mkpath
      files.each { |file| cp "#{source}/#{file}", doc/"licenses"/mod }
    end
  end

  def caveats
    <<~EOS
      Run `gomuks` once to choose a username and password before starting the service.
      The web frontend is then available at http://localhost:29325, and
      `gomuks-terminal` can log in to the same backend.
    EOS
  end

  service do
    run opt_bin/"gomuks"
    log_path var/"log/gomuks.log"
    error_log_path var/"log/gomuks.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gomuks --version-json")
    assert_path_exists bin/"gomuks-terminal"

    port = free_port
    (testpath/"config/config.yaml").write <<~YAML
      web:
        listen_address: 127.0.0.1:#{port}
        username: brew
        password_hash: unused
    YAML

    url = "http://127.0.0.1:#{port}"
    with_test_process("env", "GOMUKS_ROOT=#{testpath}", bin/"gomuks",
                      out: (testpath/"gomuks.log").to_s, err: [:child, :out]) do
      index = shell_output("curl -fsS --retry 10 --retry-connrefused --retry-delay 1 #{url}/")
      assert_match "gomuks web", index
      assert_match "gomuks-version-description", index
      assert_match "FI.MAU.GOMUKS.MISSING_COOKIE", shell_output("curl -sS #{url}/_gomuks/codeblock/monokai.css")
    end
  end
end
