class SshList < Formula
  desc "SSH connection manager with a TUI"
  homepage "https://github.com/akinoiro/ssh-list"
  url "https://github.com/akinoiro/ssh-list/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "f5f308ff56b8689402e52242b4644817ce690f7341685adbd6ab33c31766d677"
  license "GPL-3.0-only"
  head "https://github.com/akinoiro/ssh-list.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a5a698ee65e0c80cf9bfeae12f1951ddfc4283c22a3fba23eeed796972a659c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fae40b3b188d47f489896c5040301a94bac24a8d53fef8c98eecd24933bb85a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "719ba764bf1c793cbb75a24d5d9ed5050703d0d93a8df65c3f21d9b844a4dec3"
    sha256 cellar: :any,                 arm64_linux:   "c9afee1e3ad1e19581937b46ad10024a09b76e1833e0b690135f6e0e45c7799a"
    sha256 cellar: :any,                 x86_64_linux:  "99d8b5bab239daedc333fe4022300f0c8f676f86a74da02e75344b829dc0c80e"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "openssh"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/ssh-list --version")

    (testpath/".ssh/config").write <<~CONFIG
      Host brew-server
        HostName ssh.example.com
        User brew
        Port 2222
    CONFIG

    # OpenSSH normally looks up the user's home directory rather than using HOME.
    (testpath/"bin/ssh").write <<~SH
      #!/bin/sh
      exec "#{which("ssh")}" -F "$HOME/.ssh/config" "$@"
    SH
    chmod 0755, testpath/"bin/ssh"
    ENV.prepend_path "PATH", testpath/"bin"

    output = +""
    PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 40; exec #{bin}/ssh-list") do |r, w, pid|
      status = Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("connections")
        w.write "i"
        output << r.readpartial(4096) until output.include?("brew-server")
        w.write "\e"
        begin
          loop { output << r.readpartial(4096) }
        rescue EOFError, Errno::EIO
          # The PTY closes on exit.
        end
        Process.wait2(pid).last
      end
      assert_predicate status, :success?
    ensure
      unless status
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
      end
      r.close
      w.close
      Process.wait(pid) unless status
    end
    assert_match "ssh.example.com", output
    connections = JSON.parse((testpath/".ssh/ssh-list.json").read)
    server = connections.find { |connection| connection["server_name"] == "brew-server" }
    assert_equal "brew", server.fetch("username")
    assert_equal "2222", server.fetch("port")
  end
end
