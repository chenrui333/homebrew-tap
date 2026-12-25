class GotoSshManager < Formula
  desc "Terminal SSH manager with host groups and themes"
  homepage "https://github.com/grafviktor/goto"
  url "https://github.com/grafviktor/goto/archive/refs/tags/v1.7.1.tar.gz"
  sha256 "3c79526d29463b23bcc41a744833366c5f13e7328d5775a2b6c7ab7a9ab1b29f"
  license "MIT"
  head "https://github.com/grafviktor/goto.git", branch: "develop"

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
