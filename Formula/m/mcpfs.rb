class Mcpfs < Formula
  desc "Expose MCP servers as read-only Linux filesystems"
  homepage "https://github.com/openai/mcpfs"
  url "https://github.com/openai/mcpfs/archive/48b359f59fb58b7d679594d42dadaa205fd2e62c.tar.gz"
  version "0.0.0-20261201"
  sha256 "d608c86cc90cfd5f4b78f75583472a716a6407ea1511d2354d3e3a7621905fff"
  license "Apache-2.0"
  revision 1
  head "https://github.com/openai/mcpfs.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "48c6208fef7e52b9321c7a17981eb3fd1ae0aa4a21a1e47c7f1d429e160cf08e"
    sha256 cellar: :any, arm64_linux:  "5e9a231d154631e204ea07cd1fa21477b6af1623d57aa29be3755c1ec187a754"
    sha256 cellar: :any, x86_64_linux: "b513addc09704ecd0a24add13485e721f6cfdf973691c0aba290406ebc4840c4"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on :linux
  depends_on "openssl@4"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    system "cargo", "install", *std_cargo_args(path: "fusefs")
    system "cargo", "install", *std_cargo_args(path: "virtiofs")
  end

  def caveats
    <<~EOS
      Unprivileged local mounts require access to /dev/fuse and a working
      fusermount3 helper from your Linux distribution.
    EOS
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"catalog").write <<~EOS
      #["tools/find","find records"]
      #["resources/docs","browse records"]
    EOS
    assert_equal "tools/find\n", shell_output("#{bin}/mcpfs search catalog --tools RECORDS")

    output = shell_output("#{bin}/mcpfs-fusefs mount stdio:// missing -- true 2>&1", 1)
    assert_match "mountpoint must be an existing directory", output
    output = shell_output("#{bin}/mcpfs-virtiofs --guest-helper relative 2>&1", 1)
    assert_match "--guest-helper requires an absolute guest path", output
  end
end
