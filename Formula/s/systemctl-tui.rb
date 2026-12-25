class SystemctlTui < Formula
  desc "TUI for managing systemd services and their logs"
  homepage "https://github.com/rgwood/systemctl-tui"
  url "https://github.com/rgwood/systemctl-tui/archive/refs/tags/v0.9.2.tar.gz"
  sha256 "228a9337600350d26a1f17239f1666a348f7fd3df4f5dcc6bd43a1666a532207"
  license "MIT"
  head "https://github.com/rgwood/systemctl-tui.git", branch: "master"

  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/systemctl-tui")
    generate_completions_from_executable(bin/"systemctl-tui", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/systemctl-tui --version")

    # Stand in for a remote host that accepts the connection but does not run systemd.
    (testpath/"bin").mkpath
    (testpath/"bin/ssh").write <<~SH
      #!/bin/sh
      echo "$*" >> "#{testpath}/ssh.log"
      case "$*" in
        *systemd-stdio-bridge*) exit 1 ;;
      esac
    SH
    chmod 0755, testpath/"bin/ssh"
    ENV.prepend_path "PATH", testpath/"bin"
    ENV["SYSTEMCTL_TUI_DATA"] = testpath/"data"
    output = shell_output("#{bin}/systemctl-tui --host brew@example.invalid 2>&1", 1)
    assert_match "systemd-stdio-bridge not found on brew@example.invalid", output
    assert_match(/ControlMaster=auto .* -- brew@example\.invalid$/, (testpath/"ssh.log").read)
    refute_match "panicked", output
    refute_empty testpath.glob("data/systemctl-tui.log*")
  end
end
