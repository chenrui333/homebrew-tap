class GotoSshManager < Formula
  desc "Terminal SSH manager with host groups and themes"
  homepage "https://github.com/grafviktor/goto"
  url "https://github.com/grafviktor/goto/archive/refs/tags/v1.7.1.tar.gz"
  sha256 "3c79526d29463b23bcc41a744833366c5f13e7328d5775a2b6c7ab7a9ab1b29f"
  license "MIT"
  head "https://github.com/grafviktor/goto.git", branch: "develop"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "89ba3442f0f8aad1226da886402e3a59efcadd6da8f36ee67d2a11f8bd93b0af"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "afb96d171c5d3933eca01752a05e81787926ccd71bf5527f7b1a8385b7ec711c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "afb96d171c5d3933eca01752a05e81787926ccd71bf5527f7b1a8385b7ec711c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f7a944f8a67660c7128f7cd1e649ece15859cf505f97f36cc38f92d2c935f09f"
    sha256 cellar: :any,                 x86_64_linux:  "c70e5ceecf9d1fa2708853e996fb4fad80b19414524a706b5257ad4b954528dc"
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
