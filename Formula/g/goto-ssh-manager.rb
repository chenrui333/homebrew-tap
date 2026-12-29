class GotoSshManager < Formula
  desc "Terminal SSH manager with host groups and themes"
  homepage "https://github.com/grafviktor/goto"
  url "https://github.com/grafviktor/goto/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "0da3c777d2462837cd1145c807991155fceb90f3a89b1683b83d3a31a2023a96"
  license "MIT"
  head "https://github.com/grafviktor/goto.git", branch: "develop"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b59e1da60b4b4f300f7690a2fe7a63c472d299c2169310facf1b531ca2d14030"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "053f02dadada775d3352d65b9d3c7caab6846597fcd46fbc7100d6905a69100f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "053f02dadada775d3352d65b9d3c7caab6846597fcd46fbc7100d6905a69100f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d93bf48b3211a6899196d5466c514e1175d64943cf03907867e031cd94c17ceb"
    sha256 cellar: :any,                 x86_64_linux:  "c70f1a77e351c42e81bff6c8e67ca3376f5370cba3c88c77f7d2222d4bb1220a"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "openssh"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.buildVersion=v#{version}
      -X main.buildCommit=#{tap.user}
      -X main.buildBranch=master
      -X main.buildDate=#{time.strftime("%F")}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"gg"), "./cmd/goto"
  end

  test do
    home = testpath/"goto"
    home.mkpath
    assert_match "v#{version}", shell_output("#{bin}/gg -f #{home} -v")

    system bin/"gg", "-f", home, "-set-theme", "nord"
    system bin/"gg", "-f", home, "-d", "ssh_config"
    state = (home/"state.yaml").read
    assert_match "theme: nord", state
    assert_match "enable_ssh_config: false", state
    assert_match(/SSH config status:\s+disabled/, shell_output("#{bin}/gg -f #{home} -v"))
  end
end
