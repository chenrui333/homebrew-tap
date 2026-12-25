class Siltide < Formula
  desc "Terminal monitor for GPUs, NPUs, and other AI accelerators"
  homepage "https://github.com/moezdil/siltide"
  url "https://github.com/moezdil/siltide/archive/refs/tags/v0.1.5.tar.gz"
  sha256 "a8747fea9ebff4dc7487e85d987726148ddc8d9456057107cc80bccdd6f5f0c7"
  license "Apache-2.0"
  head "https://github.com/moezdil/siltide.git", branch: "main"

  # Prerelease builds are tagged like stable versions, for example v0.1.18-main.1.
  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"siltide", "--completion")
    (man1/"siltide.1").write Utils.safe_popen_read(bin/"siltide", "--man")
  end

  service do
    run [opt_bin/"siltide", "--service", "--listen", "127.0.0.1:9800"]
    keep_alive true
    log_path var/"log/siltide.log"
    error_log_path var/"log/siltide.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/siltide --version")

    snapshot = JSON.parse(shell_output("#{bin}/siltide --demo --demo-devices 2 --once --json"))
    assert_equal true, snapshot["demo"]
    nvidia = snapshot["devices"].select { |device| device["vendor"] == "nvidia" }
    assert_equal 2, nvidia.length
    assert_match "NVIDIA H100", nvidia.first["name"]
  end
end
