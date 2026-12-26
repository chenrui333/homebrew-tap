class KeepAlive < Formula
  desc "Prevent the system from sleeping and keep chat status active"
  homepage "https://github.com/stigoleg/keep-alive"
  url "https://github.com/stigoleg/keep-alive/archive/refs/tags/v2.1.1.tar.gz"
  sha256 "ea0ee5497ede5fe9a2d76faad49fa8e89d664e6434465fdd453c09cf14d0de3a"
  license "MIT"
  head "https://github.com/stigoleg/keep-alive.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3400ba31d16183d4534bb1d305e5e575d6a81771d562874a72821dc1cc61bc2c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "89ebc688354e183318f1eb55471fd3fe60317329c5f493116ae32f7ad17e7a13"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "34dfa55b919dc8453c7cc339f316f40e059671757a9406383f5fe9bdc9968fea"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c45a7568c08651812ca28bcd117494f81bd68dfc11586ce263b5b09e70922bdd"
    sha256 cellar: :any,                 x86_64_linux:  "2549e2dd6b09259353abb71e77a6c5b8545638c24c4535f47a453c949602d8fe"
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
