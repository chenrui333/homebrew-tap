class Logria < Formula
  desc "TUI for viewing, filtering and parsing live logs"
  homepage "https://github.com/ReagentX/Logria"
  url "https://github.com/ReagentX/Logria/archive/refs/tags/0.6.0.tar.gz"
  sha256 "b30379438613a25b32e7f579bb0bf3cd5e03fbf8adbc0398c63460a7bb88982f"
  license "GPL-3.0-or-later"
  head "https://github.com/ReagentX/Logria.git", branch: "develop"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2447b77a5700dad7ac9ed70c094211f09b731fe14a3d4463dfb4051ce5323d2b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c47b7d90269ded4cebb1b8edef1652bf9f7a4d70ceacf8131d2bdeb1d93c2ecb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6a79451255fe2b556d839fe9c485158451d33dcee50ba1089b6884fd244b74f2"
    sha256 cellar: :any,                 arm64_linux:   "fee3839b9633aeee43feb77de12d39cf604b61999d2feb76dc106f419c391131"
    sha256 cellar: :any,                 x86_64_linux:  "b68ae59983b869d079dc37b795990c333a22d0d8bd7b4069bf812b53b3b2cda2"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # Upstream sets the crate version from the tag when it builds releases.
    if build.stable?
      inreplace "Cargo.toml", 'version = "0.0.0"', "version = \"#{version}\""
      inreplace "Cargo.lock", "name = \"logria\"\nversion = \"0.0.0\"", "name = \"logria\"\nversion = \"#{version}\""
    end

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/logria --version")

    (testpath/"emit").write <<~SH
      #!/bin/sh
      echo "homebrew ready" >&2
    SH
    (testpath/"emit").chmod 0755

    env = { "TERM" => "xterm-256color", "LOGRIA_USER_HOME" => testpath.to_s, "LOGRIA_ROOT" => "logria" }
    output = +""
    PTY.spawn(env, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/logria --exec #{testpath}/emit") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("homebrew ready")
        w.write "\u0003"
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

    assert_match "homebrew ready", output
    session = JSON.parse((testpath/"logria/sessions").children.first.read)
    assert_equal ["#{testpath}/emit"], session.fetch("commands")
    assert_equal "Command", session.fetch("stream_type")
  end
end
