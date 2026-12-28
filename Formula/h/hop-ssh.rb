class HopSsh < Formula
  desc "SSH connection manager with embedded terminal panes"
  homepage "https://github.com/p-arndt/hop"
  url "https://github.com/p-arndt/hop/archive/refs/tags/v0.18.1.tar.gz"
  sha256 "ea2fa32a1a621ccd9b90b6de8778a44a0d7d61a07ab18f9a32410d1d60ae5e3e"
  license "MIT"
  head "https://github.com/p-arndt/hop.git", branch: "main"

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
