class Ssm < Formula
  desc "Terminal Secure Shell Manager"
  homepage "https://github.com/lfaoro/ssm"
  url "https://github.com/lfaoro/ssm/archive/refs/tags/2.6.1.tar.gz"
  sha256 "808482609217d7010cbcc003135d9e9cea6be561c796325ab5b9c11f04df8e70"
  license "BSD-3-Clause"
  head "https://github.com/lfaoro/ssm.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4f6d05884c509f4215ac045c4169ca13c10fe8af30611649b77f991931bc4ad8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b6fdcf8f0c4edf307946a91b159e6e323f0c89912100ba7a351d1c49b9d80f53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0bd1871760fc4c0a84fff427681e6132969a1b743881f48d99270008bda32604"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8c56529da2ecc07b09e0208f0d64a9e9a2cac769d99ac955484869b13b8f14ac"
    sha256 cellar: :any,                 x86_64_linux:  "f938e0747fec052b3c0e48532e125127003f02fad285046b0a0c721c2e87c934"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.BuildVersion=#{version} -X main.BuildDate=#{time.iso8601} -X main.BuildSHA=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ssm --version")

    # The SSH config is parsed before the TUI starts; without a TTY ssm stops there
    ssh_config = testpath/"ssh_config"
    ssh_config.write <<~EOS
      Host demo
        HostName 192.0.2.1
        User alice
    EOS
    chmod 0600, ssh_config
    output = shell_output("#{bin}/ssm --config #{ssh_config} 2>&1 </dev/null", 1)
    assert_match "not an interactive terminal", output

    output = shell_output("#{bin}/ssm --config #{testpath}/missing_config 2>&1 </dev/null", 1)
    assert_match "missing_config: no such file or directory", output
  end
end
