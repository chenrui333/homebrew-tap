class Unrar < Formula
  desc "Extract, view, and test RAR archives"
  homepage "https://www.rarlab.com/"
  url "https://www.rarlab.com/rar/unrarsrc-7.3.3.tar.gz"
  sha256 "d4221a218c58be33154e0aba4249b6f5eb022e9f72fa7ba3d61906f63be8c970"
  license "UnRAR"

  livecheck do
    url "https://www.rarlab.com/rar_add.htm"
    regex(/href=.*?unrarsrc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3cff1fd26dd9e8ec4c983aa77f459672187e831c02d53b00f9f47f143b3ffe3c"
    sha256 cellar: :any, arm64_tahoe:   "8721fac94d92bde6450bfe1864aa63e563aaef716a824777699d5cca647c7d1f"
    sha256 cellar: :any, arm64_sequoia: "dfb9dcda72e949e4dc46eedcec56bc6b8982f603e29aab1b625a405f00b553bc"
    sha256 cellar: :any, arm64_linux:   "1a5a1fed866a8bf5b89c6431a0b326ee244795be3412b21b11d7faa20f59e08b"
    sha256 cellar: :any, x86_64_linux:  "bc63499924f4f610c38d7af3f824e9b64abdb580407c6f6c6a46f8be462afab8"
  end

  deny_network_access!

  def install
    inreplace "makefile", "libunrar.so", "libunrar.dylib" if OS.mac?

    system "make"
    bin.install "unrar"

    # Explicitly clean up for the library build to avoid an issue with an
    # apparent implicit clean which confuses the dependencies.
    system "make", "clean"
    system "make", "lib"
    lib.install shared_library("libunrar")
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    contentpath = "directory/file.txt"
    rarpath = testpath/"archive.rar"
    data = [
      "UmFyIRoHAM+QcwAADQAAAAAAAACaCHQggDIACQAAAAkAAAADtPej1LZwZE",
      # spellchecker:ignore-next-line
      "QUMBIApIEAAGRpcmVjdG9yeVxmaWxlLnR4dEhvbWVicmV3CsQ9ewBABwA=",
    ].join

    rarpath.write data.unpack1("m")
    assert_equal contentpath, shell_output("#{bin}/unrar lb #{rarpath}").strip

    system bin/"unrar", "x", rarpath, testpath
    assert_equal "Homebrew\n", (testpath/contentpath).read
  end
end
