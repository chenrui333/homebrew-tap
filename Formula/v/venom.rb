# framework: cobra
class Venom < Formula
  desc "Manage and run your integration tests with efficiency"
  homepage "https://github.com/ovh/venom"
  url "https://github.com/ovh/venom/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "de7ef1f7794d0aa3e3dceb55cc54e44d4a52594bf1e9af0e9c73f85e6071cfd3"
  license "Apache-2.0"
  revision 1
  head "https://github.com/ovh/venom.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9faecd9ac50b40c472ca1b9024f43edf1af2529c4870d66d8c51b114216280c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7ec4b10755823ff2d7b819087d149025e8850f6c325090338a72e43d0e582ca0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "43cc5bb50a8d478ea732c53fb5ee5f0b5ba2e7233f8daafa88782c96b8a5e850"
    sha256 cellar: :any,                 arm64_linux:   "8ac6954997f36a90a0abc3f7f87f7b0b4641b3d578581bd69d2b81614bac2a2c"
    sha256 cellar: :any,                 x86_64_linux:  "fa89356ca180dbd27c2197891054c4240ec4ad8ffd76f5477232a73a10ba2ca6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = "-X github.com/ovh/venom.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/venom"

    generate_completions_from_executable(bin/"venom", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/venom version")

    (testpath/"test.yml").write <<~EOS
      name: Simple Test
      testcases:
        - name: Test echo
          steps:
            - script:
                name: Echo Hello
                script: echo "Hello, world!"
                assertions:
                  - result.code ShouldEqual 0
                  - result.systemout ShouldContainSubstring "Hello, world!"
    EOS

    output = shell_output("#{bin}/venom run test.yml").gsub(/\e\[(\d+)m/, "")
    assert_equal <<~EOS, output
      \t  [trac] writing venom.log
       • Simple Test (test.yml)
       \t• Test-echo PASS
      final status: PASS
    EOS

    (testpath/"schema.sql").write "CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT);"
    (testpath/"fixtures/users.yml").write <<~YAML
      - id: 1
        name: brew
    YAML
    (testpath/"fixtures.yml").write <<~YAML
      name: Fixtures
      testcases:
        - name: load
          steps:
            - type: dbfixtures
              database: sqlite3
              dsn: test.db
              schemas: [schema.sql]
              folder: fixtures
        - name: query
          steps:
            - type: sql
              driver: sqlite
              dsn: test.db
              commands: ["SELECT name FROM users"]
              assertions:
                - result.queries.queries0.rows.rows0.name ShouldEqual brew
    YAML
    output = shell_output("#{bin}/venom run fixtures.yml").gsub(/\e\[(\d+)m/, "")
    assert_match "final status: PASS", output
  end
end
