class SystemctlTui < Formula
  desc "TUI for managing systemd services and their logs"
  homepage "https://github.com/rgwood/systemctl-tui"
  url "https://github.com/rgwood/systemctl-tui/archive/refs/tags/v0.9.2.tar.gz"
  sha256 "228a9337600350d26a1f17239f1666a348f7fd3df4f5dcc6bd43a1666a532207"
  license "MIT"
  head "https://github.com/rgwood/systemctl-tui.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3b1b3ae6e06558c565e76171c7ee4c2e8a7ae774876d1373f8f8584b4f68330b"
    sha256 cellar: :any, arm64_linux:  "66c0e9f510b8736f329b759cc4870d76746b43d54c3c501d6cdbb9f2ff7a7e60"
    sha256 cellar: :any, x86_64_linux: "618d74f7db810550b1f81174cc6ec87ecb08211205b1ca748f9dafd54a679474"
  end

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
