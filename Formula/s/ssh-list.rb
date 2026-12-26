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

    (testpath/".ssh/ssh-list.json").write <<~JSON
      [
        {
          "server_name": "brew-server",
          "group_name": "Work",
          "username": "brew",
          "hostname": "ssh.example.com",
          "port": "2222",
          "options": ""
        }
      ]
    JSON

    output = +""
    PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 40; exec #{bin}/ssh-list") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("brew-server")

          w.write "\e"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("TERM", pid)
        rescue Errno::ESRCH
          nil
        end
      end
    end
    assert_match "ssh.example.com", output
  end
end
