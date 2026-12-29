class KeepAlive < Formula
  desc "Prevent the system from sleeping and keep chat status active"
  homepage "https://github.com/stigoleg/keep-alive"
  url "https://github.com/stigoleg/keep-alive/archive/refs/tags/v2.1.2.tar.gz"
  sha256 "b9e8e201fdc055721a63efec4718c8bd1e5dd0409d4ef52c97ffde31a7d62fd2"
  license "MIT"
  head "https://github.com/stigoleg/keep-alive.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d4b19ae0e34cdb8e7b441af82a39ad64dee9fa3402a4b76b34f6248eadf9533e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "49b8bcae5dda1aca50677221964e740b0b09acb9bb2686e81ebf1798c31b5038"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ab58251d0f54c7de2f4ed2d78f5309bec84db03fbf678efbd042d768a92cdc82"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "cc8db85e37c4be46eb0580b2c6a26475d61f6abb70df4fe563b2c24357764e5f"
    sha256 cellar: :any,                 x86_64_linux:  "590c5b87725e595594d77a5a5afdd1c82961c73abd4d4ef2ee58313fe295561c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", output: bin/"keepalive"),
           "./cmd/keepalive"

    system "go", "run", "./cmd/gen-docs"
    man1.install Dir["man/*.1"]
    generate_completions_from_executable(bin/"keepalive", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"keepalive", "--plain", "--origin", "service"]
    keep_alive successful_exit: false
    process_type :interactive
    log_path var/"log/keepalive.log"
    error_log_path var/"log/keepalive.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/keepalive --version")

    config = testpath/"config.toml"
    system bin/"keepalive", "config", "set", "--config", config, "battery=20", "active=true"
    settings = JSON.parse(shell_output("#{bin}/keepalive config show --json --config #{config}"))["settings"]
    assert_equal({ "value" => 20, "source" => "file" }, settings["battery"])
    assert_equal({ "value" => true, "source" => "file" }, settings["active"])
  end
end
