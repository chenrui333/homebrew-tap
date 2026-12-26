class Lssh < Formula
  desc "TUI list-select SSH, SCP and SFTP client tools"
  homepage "https://github.com/blacknon/lssh"
  url "https://github.com/blacknon/lssh/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "de89a9964e433bfee5a598005a528cccbf16d5077cc5a7a24aca35322e69d2ed"
  license "MIT"
  head "https://github.com/blacknon/lssh.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "24983921d3c8eb0b7daada974e904339a15be2a12532d0ca2832062e7b25c978"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "71de78d1bf2b60eb500236c7ee49aad3467af24cb2b73d52fd7f3cd13ae70f58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ac98c055e2c9e25344f5f37772ce82f00f54d7b8bfa1a60d16c62adbde9c2c0d"
    sha256 cellar: :any,                 arm64_linux:   "272fb4dec3c90bccb684ff355c9092d79fcfe261e209459f66389e5db860bf18"
    sha256 cellar: :any,                 x86_64_linux:  "96a3fca62d5c28199e9aae0de8c8c0ad57ae4d5716b7f8c5182dc5a2a456ee87"
  end

  depends_on "go" => :build

  conflicts_with "patchutils", because: "both install `lsdiff` binaries"

  deny_network_access!

  def install
    # The PKCS#11 support requires cgo, which Homebrew disables on Linux ARM.
    if OS.linux? && Hardware::CPU.arm?
      ENV["CGO_ENABLED"] = "1"
      # Workaround to avoid patchelf corruption when cgo is required
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    %w[lssh lscp lsftp lssync lsdiff lsshfs lsmon lsshell lsmux lspipe].each do |cmd|
      system "go", "build", *std_go_args(output: bin/cmd), "./cmd/#{cmd}"
    end

    bash_completion.install Dir["completion/bash/*"]
    fish_completion.install Dir["completion/fish/*"]
    zsh_completion.install Dir["completion/zsh/*"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lssh --version")

    (testpath/"lssh.toml").write <<~TOML
      [common]
      user = "brew"
      key = "~/.ssh/id_ed25519"

      [server.web01]
      addr = "192.0.2.10"

      [server.db01]
      addr = "192.0.2.20"
    TOML
    %w[lssh lsdiff].each do |cmd|
      assert_equal "lssh Server List:\n  db01\n  web01\n",
                   shell_output("#{bin}/#{cmd} --file #{testpath}/lssh.toml --list")
    end

    (testpath/"invalid.toml").write <<~TOML
      [server.web01]
      user = "brew"
      pass = "test"
    TOML
    assert_match "web01: 'addr' is not set.",
                 shell_output("#{bin}/lssh --file #{testpath}/invalid.toml --list 2>&1", 1)
  end
end
