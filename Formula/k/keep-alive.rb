class KeepAlive < Formula
  desc "Prevent the system from sleeping and keep chat status active"
  homepage "https://github.com/stigoleg/keep-alive"
  url "https://github.com/stigoleg/keep-alive/archive/refs/tags/v2.1.1.tar.gz"
  sha256 "ea0ee5497ede5fe9a2d76faad49fa8e89d664e6434465fdd453c09cf14d0de3a"
  license "MIT"
  head "https://github.com/stigoleg/keep-alive.git", branch: "main"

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
