class HopSsh < Formula
  desc "SSH connection manager with embedded terminal panes"
  homepage "https://github.com/p-arndt/hop"
  url "https://github.com/p-arndt/hop/archive/refs/tags/v0.18.1.tar.gz"
  sha256 "ea2fa32a1a621ccd9b90b6de8778a44a0d7d61a07ab18f9a32410d1d60ae5e3e"
  license "MIT"
  head "https://github.com/p-arndt/hop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "12a82d933f442bba10ba1a7ec82225dbcf11db91dacc086380340bc8e72f4a3a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "32336779e5cde807a68293c6cbce00a7abef03d459eff7f064802e1cec6d2537"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "32336779e5cde807a68293c6cbce00a7abef03d459eff7f064802e1cec6d2537"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2c563818c3f999a7a33633330693d841834551584757d7597b75f922029705e9"
    sha256 cellar: :any,                 x86_64_linux:  "c316df2b9b3bbc9927b74d736d44cfd9a759f0c60e1d4000a0524e2ab27d968b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    buildinfo = "github.com/p-arndt/hop/internal/buildinfo"
    ldflags = %W[
      -X #{buildinfo}.Version=#{version}
      -X #{buildinfo}.Commit=#{tap.user}
      -X #{buildinfo}.Date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: libexec/"hop")
    # The update notice offers to overwrite the installed binary.
    (bin/"hop").write_env_script libexec/"hop", HOP_NO_UPDATE_CHECK: "1"
  end

  def caveats
    <<~EOS
      When it starts, hop adds an Include line for its own hosts to ~/.ssh/config.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hop version")

    assert_match "added brew -> tap@example.com:2222", shell_output("#{bin}/hop add brew tap@example.com:2222")
    (testpath/"ssh_config").write <<~EOS
      Host cellar
        HostName cellar.example.com
        User keg
    EOS
    assert_match "imported 1 hosts", shell_output("#{bin}/hop import ssh_config")
    hosts = shell_output("#{bin}/hop list").lines(chomp: true)
    assert_includes hosts, "brew\ttap@example.com:2222"
    assert_includes hosts, "cellar\tkeg@cellar.example.com:22"
  end
end
