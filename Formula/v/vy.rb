class Vy < Formula
  desc "Explore and query JSON and YAML in the terminal"
  homepage "https://vy.ynqa.dev"
  url "https://github.com/ynqa/vy/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "b4a24b843a8794a8564a3d56dad40d014d15af20bca111db7f5f77c91c655d93"
  license "MIT"
  head "https://github.com/ynqa/vy.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "61a65e0b2d88d0989214de57c6a237770c7c9b49386e30dc106fcfadf4427e10"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "979098be2f7c8c071bbfebdec4a6ba1ff1c058e5dfb79e14e2ba16fae0717c73"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "11fd0c8a328dcb1488f47aeb9d0c526bf4cb3fe77ec8f7434cdf0dd9e9e94eef"
    sha256 cellar: :any,                 arm64_linux:   "266cfdab1cae9711cb07aba00e66221bbb7d0ffb2cc75cde47dd684996096a2f"
    sha256 cellar: :any,                 x86_64_linux:  "61cc107df22bb58d4b6bcb6bf111f14b40f81442e17c6d4a9f49b937bb1ce7f0"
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

    assert_match version.to_s, shell_output("#{bin}/vy --version")

    assert_match "No such file or directory", shell_output("#{bin}/vy missing.json 2>&1", 1)

    (testpath/"doc.json").write '{"name": "homebrew", "count": 2}'
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/vy doc.json > selected.json") do |r, w, pid|
      Timeout.timeout(30) do
        # Answer the cursor position query, then print one value and exit.
        output << r.readpartial(4096) until output.include?("\e[6n")
        # Every key redraws the screen, so wait for its result before sending the next one.
        wait_for = lambda do |text|
          output << r.readpartial(4096) until output.gsub(/\e\[[0-9;?]*[A-Za-z]/, "").include?(text)
        end
        w.write "\e[1;1R"
        wait_for.call "count"
        w.write ":"
        wait_for.call "write"
        w.write "\u0015print @0 .name"
        wait_for.call "print @0 .name"
        w.write "\r"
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

    assert_equal "\"homebrew\"\n", (testpath/"selected.json").read
  end
end
