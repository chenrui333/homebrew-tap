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
    manifest_sha256 "63ce4cebb59050bcfd199117f3cbba83121db54939f107c67c0a8b3e5807e3e2"
    sha256 cellar: :any, arm64_linux:  "d633a1c7df72e68b5d4ec404982bee05bcc4b2c3e3db634ffd8d6ac984adff3a"
    sha256 cellar: :any, x86_64_linux: "2b9f520b1af568a2436c79aeb68f0593599d320dd1d26dea32e6f58521f10c0c"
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
