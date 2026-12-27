class Chock < Formula
  desc "Sandbox-first AI coding harness"
  homepage "https://chock.ws"
  # Pin the snapshot commit rather than relying on retention of nightly tags.
  url "https://github.com/LilithSemi/chock/archive/99814ea06a7c3dcfcb038507c4c6cc3294854ba6.tar.gz"
  version "0.1.0-unstable-20261220-99814ea"
  sha256 "07394c14e00bd25ca8d12983f4ab47d827bcf318dfde002afa25c85f1aefcba2"
  license "Apache-2.0"
  head "https://github.com/LilithSemi/chock.git", branch: "master"

  livecheck do
    skip "Nightly tags are pruned, so each snapshot is pinned to its commit"
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "06954be2246bc6ea8de4523b923c9b96b380471261e1fc2cbc5c7bbc06420a11"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1ad517ff8bc49771b21bdb67bc5c0df51799f04dffb905a7abb53355dd0447af"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "65a02ff918437646826cc24ed41d12f0fefd43b7d0973f1890ad598131140d44"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1c477257df64a294700c4987dec6dddfe5746e652075f9b4bd8bd820ed1f0fad"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7f026ea6db99307deeeab34a5aa539ac5cef81eb343557cbb0bee6b96affb137"
  end

  depends_on "typescript" => :build
  depends_on "zig" => :build

  # An explicit allowlist denies other phases; only the loopback fixture needs network.
  allow_network_access! :test

  def fetch
    ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/"zig-cache"
    system "zig", "build", "--fetch=all"
  end

  def install
    ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/"zig-cache"
    system "zig", "build", *std_zig_args(release_mode: :fast), "-Dversion=#{version}"
  end

  service do
    run [opt_bin/"chock", "daemon"]
    keep_alive true
    log_path var/"log/chock.log"
    error_log_path var/"log/chock.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chock --version")
    ENV["XDG_STATE_HOME"] = testpath/"state"
    (testpath/"project").mkpath
    daemon_socket = testpath/"daemon.sock"
    daemon_pid = spawn bin/"chock", "daemon", "--socket", daemon_socket.to_s,
                       out: (testpath/"daemon.log").to_s, err: (testpath/"daemon.log").to_s
    begin
      100.times do
        break if File.socket?(daemon_socket)

        sleep 0.1
      end
      assert File.socket?(daemon_socket), (testpath/"daemon.log").read
      port = free_port
      pid = spawn bin/"chock", "serve", "--daemon", "unix:#{daemon_socket}",
                  "--project", (testpath/"project").to_s, "--host", "127.0.0.1", "--port", port.to_s,
                  "--external-url", "http://127.0.0.1:#{port}",
                  out: (testpath/"serve.log").to_s, err: (testpath/"serve.log").to_s
      # A new daemon has no account yet, so the start page redirects to the setup page.
      output = shell_output(
        "curl --location --compressed --fail --silent --retry 10 --retry-connrefused --retry-delay 1 --max-time 5 " \
        "http://127.0.0.1:#{port}/",
      )
      assert_match "<html", output
      system "curl", "--compressed", "--fail", "--silent", "--output", "chock-web.wasm",
             "http://127.0.0.1:#{port}/chock-web.wasm"
      assert_equal "\0asm", (testpath/"chock-web.wasm").binread(4)
    ensure
      [pid, daemon_pid].compact.each do |owned_pid|
        Process.kill("TERM", owned_pid)
        Process.wait(owned_pid)
      end
    end
  end
end
