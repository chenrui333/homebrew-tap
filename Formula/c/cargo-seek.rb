class CargoSeek < Formula
  desc "TUI for searching, adding and installing Cargo crates"
  homepage "https://github.com/tareqimbasher/cargo-seek"
  url "https://github.com/tareqimbasher/cargo-seek/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "19661d60ca105a0ebc65df35255f9a00aece58784f41d25fbe193f8c7e48a7ea"
  license "MIT"
  head "https://github.com/tareqimbasher/cargo-seek.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5b330a317bab4581b90ccb0fe7eb5a6ad064079bb18c41051f8eff964230c22d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e15b49b359015e90e1e53de8abc56ebab9a9f8703e04f0cd907e3c12cbc27ffc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9a39a571ddebe707da2fcd4531d080b8852f93f82cb50e7fa088cd129cc0544b"
    sha256 cellar: :any,                 arm64_linux:   "a317c07934563c69819e0b406551d18974a4dd3c2d5826e1ff8cb819224a86e9"
    sha256 cellar: :any,                 x86_64_linux:  "c26dda90fea7d7e08d8876e66111e685545ae4177a38e791011b81ce346e8588"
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

    ENV["CARGO_SEEK_CONFIG"] = testpath/"config"
    ENV["CARGO_SEEK_DATA"] = testpath/"data"
    assert_match version.to_s, shell_output("#{bin}/cargo-seek --version")

    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/cargo-seek") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next if output.exclude?("SYMBOLS:")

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
    assert_match "SYMBOLS:", output
    refute_match "panicked", output

    (testpath/"config/config.toml").write "styles = [\n"
    output = shell_output("#{bin}/cargo-seek 2>&1", 1)
    assert_match "config.toml", output
    refute_match "This is a bug", output
  end
end
