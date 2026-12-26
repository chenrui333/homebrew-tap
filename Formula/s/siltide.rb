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

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "718781eb27ab38eb4d7ec91065fb661ad4e4fdb7e4a538aaed1c593571bf046e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "73da41f7623cb218eb1207c450937163615fafd82714845f4b96e0aa8187966f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6dca3b04d9fda8a347211255a212d19125161fc78349baa3c8867be6164a799a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "12fcf6d7a0b7aa97da4cd26292503fe89fb679f794bea3f7185b85da7958d4c2"
    sha256 cellar: :any,                 x86_64_linux:  "b98c98bea3377e4879035dbab3f5d8b46c1dd9bfbf97179aef85e85821766c50"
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
