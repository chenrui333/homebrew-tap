class SshList < Formula
  desc "SSH connection manager with a TUI"
  homepage "https://github.com/akinoiro/ssh-list"
  url "https://github.com/akinoiro/ssh-list/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "f5f308ff56b8689402e52242b4644817ce690f7341685adbd6ab33c31766d677"
  license "GPL-3.0-only"
  head "https://github.com/akinoiro/ssh-list.git", branch: "main"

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
