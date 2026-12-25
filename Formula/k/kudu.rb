class Kudu < Formula
  desc "Manage QEMU virtual machines in the terminal"
  homepage "https://github.com/pythops/kudu"
  url "https://github.com/pythops/kudu/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "9cbcf90ce1f52bd2ede266855019f74381457d53d2c865f4b4243429f0c0ea10"
  license "GPL-3.0-or-later"
  head "https://github.com/pythops/kudu.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "52f6e62a1548ff656d294fdb4d5fd14100c47559105f819a7f59838609cfe966"
    sha256 cellar: :any, arm64_linux:  "b968962c186b505f43b26ab8823398bc760a0f816d7a5702b695b0e259f01b94"
    sha256 cellar: :any, x86_64_linux: "7e59c3e100360aa0c5441e7fc719cbfc4dbc4b5d04b662c08ca5383f511c3b52"
  end

  depends_on "rust" => :build
  depends_on :linux
  depends_on "passt"
  depends_on "qemu"
  depends_on "xorriso"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"

    assert_match version.to_s, shell_output("#{bin}/kudu --version")
    ENV["TERM"] = "xterm"
    ENV["XDG_RUNTIME_DIR"] = testpath/"run"
    output = +""

    PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 30; exec #{bin}/kudu") do |r, w, pid|
      Timeout.timeout(10) do
        begin
          until output.include?("KVM")
            output << r.readpartial(4096)
            # Crossterm needs a terminal response before drawing the dashboard.
            w.write "\e[1;1R" if output.sub!("\e[6n", "")
          end
        rescue EOFError, Errno::EIO
          flunk "Kudu exited before rendering its VM dashboard: #{output}"
        end
        w.write "q"
        begin
          loop { output << r.readpartial(4096) }
        rescue EOFError, Errno::EIO
          nil
        end
        _, status = Process.wait2(pid)
        pid = nil
        assert_predicate status, :success?
      end
    ensure
      if pid
        Process.kill("TERM", pid)
        Process.wait(pid)
      end
    end

    assert_match "KVM", output
    assert_path_exists testpath/".local/share/kudu/vms"
    assert_path_exists testpath/"run"
  end
end
