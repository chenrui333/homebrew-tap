class Azazel < Formula
  desc "Runtime security tracer using eBPF for malware analysis sandboxes"
  homepage "https://github.com/beelzebub-labs/azazel"
  url "https://github.com/beelzebub-labs/azazel/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "26777dd72ef4755d5b68b2c7278ef7df4d2bfa93260e560366f19ccc33c71d85"
  license "GPL-2.0-only"
  head "https://github.com/beelzebub-labs/azazel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "672830c9fe86629d217d80a2c7d00564648c49bcc40399cdca02cdd28c13fd62"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "695e28324ae7aa718dd2717b662414bd9740209fe0e95b9087c5e44aaa6c4dfc"
    sha256 cellar: :any,                 x86_64_linux: "e39c9229ea5d56c236ef719ba070ab98c58d9b75c4a53e4600c7ca11702339c9"
  end

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/azazel/cmd.Version=#{version}")

    generate_completions_from_executable(bin/"azazel", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/azazel version")

    output = shell_output("#{bin}/azazel run-sandbox --sample #{testpath}/missing.elf 2>&1", 1)
    assert_match "sample file does not exist: #{testpath}/missing.elf", output
  end
end
