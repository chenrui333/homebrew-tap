class Tukai < Formula
  desc "Terminal-based touch typing application"
  homepage "https://github.com/hlsxx/tukai"
  url "https://github.com/hlsxx/tukai/archive/refs/tags/v0.2.3.tar.gz"
  sha256 "d14ab87bfdfb8312cd12c6f671486ae0afde0036441cf0d1df0f425f7278d9bd"
  license "MIT"
  head "https://github.com/hlsxx/tukai.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "507ce3028a33ba5ba51f975ca3668499f1e13865eec532cffb658555ecf3148c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "488680698f1b37798c0dfbaa6b2fb1853032bd98fc4986adb7ea546fe3aecf1c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b612fae620c8e7728f7e26ad813a4c65776dc0de65cce1c86e3653fed7c056b3"
    sha256 cellar: :any,                 arm64_linux:   "40393dc558cfbec0ab469e244d431b94c2133991035a45614be820ca046d5156"
    sha256 cellar: :any,                 x86_64_linux:  "629b44e91e63d0ad133fdf53c82999d2a5de79456df6bd67fad69d6d1f1ce75e"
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

    # The version is only shown in the title of the interface.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/tukai") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next if output.exclude?("Transparent")

          w.write "\u0003"
          break
        end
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
      # macOS cannot reap the child while its output is unread.
      r.close
      w.close
      begin
        Process.wait(pid)
      rescue Errno::ECHILD
        nil
      end
    end
    assert_match "v#{version}", output
    assert_match "Transparent", output
    refute_match "panicked", output
  end
end
