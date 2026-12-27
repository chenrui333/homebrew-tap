class Azazel < Formula
  desc "Runtime security tracer using eBPF for malware analysis sandboxes"
  homepage "https://github.com/beelzebub-labs/azazel"
  url "https://github.com/beelzebub-labs/azazel/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "26777dd72ef4755d5b68b2c7278ef7df4d2bfa93260e560366f19ccc33c71d85"
  license "GPL-2.0-only"
  head "https://github.com/beelzebub-labs/azazel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_linux:  "3618fa6aab8c9229579a14e3e4ce0cdbab9dbcab421ea27d2f4254b1d67215f6"
    sha256 cellar: :any,                 x86_64_linux: "a3ed120cad58cf22ead005fbe858479cbcc9b953c433ca6022acfbc53664d14a"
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
