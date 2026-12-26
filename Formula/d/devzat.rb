class Devzat < Formula
  desc "Chat server that people join over SSH"
  homepage "https://github.com/quackduck/devzat"
  url "https://github.com/quackduck/devzat/archive/refs/tags/release-86c1ea0.tar.gz"
  # Releases are named after commits, so the version starts with the UTC release time.
  version "20261224.180851.86c1ea0"
  sha256 "ce482b208e1389099d85d46ef5bda5a15346989963c55b0f4d179fa6c1fa72b7"
  license "MIT"
  head "https://github.com/quackduck/devzat.git", branch: "main"

  livecheck do
    skip "releases are named after commits"
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8909fad1fda64cb760089de36fb3df734ae07e871174ab995cd44e098dee3b31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0c2ffc62d4f571989462c6fa11e2038fc1d24e15a6d2caf7b92581baa4a024cd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0c2ffc62d4f571989462c6fa11e2038fc1d24e15a6d2caf7b92581baa4a024cd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c6128fca168dee309d7d886dc83ded8d9226448fec73fd286bf391d0a9d4f8da"
    sha256 cellar: :any,                 x86_64_linux:  "f0e0808e1dea852b8779c347dfa5bd6ae5d0ce9c3b0e078c0e9ab11e08b9fd14"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "openssh" => :test
  end

  # The test joins a local chat server over loopback.
  allow_network_access! :test

  def fetch
    # Anyone who can reach the server can trigger GO-2026-5013, GO-2026-5016 and GO-2026-5018 in
    # x/crypto and GO-2026-4815 in x/image.
    # TODO: Remove when https://github.com/quackduck/devzat/blob/main/go.mod requires these versions.
    unless build.head?
      system "go", "get", "golang.org/x/crypto@v0.56.0", "golang.org/x/image@v0.45.0"
      system "go", "mod", "tidy"
    end
    system "go", "mod", "download"
  end

  def install
    commit = if build.head?
      Utils.git_short_head
    else
      version.to_s.split(".").last
    end
    ldflags = %W[
      -s -w
      -X main.unameCommit=#{commit}
      -X main.unameTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  # Devzat creates its host key world-readable, so keep other users out of the directory.
  post_install_steps do
    mkdir_p "devzat", base: :var
    set_permissions "devzat", "0700", base: :var, recursive: false
  end

  def caveats
    <<~EOS
      The service keeps its configuration, host key and data in:
        #{var}/devzat
      By default anyone who can reach ports 2221 and 8080 can join.
    EOS
  end

  service do
    run [opt_bin/"devzat"]
    keep_alive true
    working_dir var/"devzat"
    log_path var/"log/devzat.log"
    error_log_path var/"log/devzat.log"
  end

  test do
    require "digest"
    require "pty"
    require "timeout"

    port = free_port
    commit = version.to_s.split(".").last
    system "ssh-keygen", "-q", "-t", "ed25519", "-N", "", "-f", testpath/"id"
    # Private mode disables the anonymous listener. Devzat identifies users by the hash of the SSH key blob.
    user_id = Digest::SHA256.hexdigest((testpath/"id.pub").read.split[1].unpack1("m0"))
    (testpath/"devzat.yml").write <<~YAML
      port: #{port}
      private: true
      allowlist:
        "#{user_id}": brew
      data_dir: #{testpath}/data
      key_file: #{testpath}/hostkey
    YAML

    # The unreachable proxy skips the download of a Tor exit node list at startup.
    server = ["env", "HTTPS_PROXY=http://127.0.0.1:1", "NO_PROXY=", "no_proxy=", "PORT=", "DEVZAT_CONFIG=devzat.yml",
              bin/"devzat"]
    with_test_process(*server, [:out, :err] => (testpath/"server.log").to_s) do
      output = +""
      # Let SSH retry until the listener accepts connections, not just until the host key exists.
      ssh = %W[ssh -tt -F /dev/null -p #{port} -i #{testpath}/id -o IdentitiesOnly=yes
               -o BatchMode=yes -o ConnectionAttempts=30 -o ConnectTimeout=5
               -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null brew@127.0.0.1]
      PTY.spawn(*ssh) do |r, w, pid|
        Timeout.timeout(60) do
          output << r.readpartial(4096) until output.include?("Welcome")
          w.write "uname\r"
          output << r.readpartial(4096) until output.include?(commit)
          w.write "exit\r"
          loop { output << r.readpartial(4096) }
        end
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
        # Unread output blocks reaping on macOS until both ends are closed.
        r.close
        w.close
        Process.wait(pid)
      end
      screen = output.gsub(/\e\[[0-9;?]*[A-Za-z]/, "")
      assert_match "Welcome to the chat", screen
      assert_match "Devzat (#{commit})", screen
    end
  end
end
