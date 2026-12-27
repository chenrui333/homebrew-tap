class Sflowtool < Formula
  desc "Utilities and scripts for analyzing sFlow data"
  homepage "https://inmon.com/technology/sflowTools.php"
  url "https://github.com/sflow/sflowtool/archive/refs/tags/v6.12.tar.gz"
  sha256 "b69ffbe75d2eebe161467bea05d5a5d6d6791e70cd9cd9b4590243c56f33b832"
  license :cannot_represent

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b78ec3b33c4e7666ebbe27ae3773b669033c4142fedf20a6e63f6f08a570a9d4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "45a07ea3201bc714ab3fec11f49d27d05145324880e945da04ff41099ab4fcf7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "eaf1291d76184bfefc1ec23b68589b0f362fcf3cf55a522b7ddd859dff522f84"
    sha256 cellar: :any,                 arm64_linux:   "5f9aa0b9081143959cec93a36a2c8917e4df71abc02d22811ffe4ddc6294deb4"
    sha256 cellar: :any,                 x86_64_linux:  "866cdad4ec714087762695868d88d8eace215f9c9c1eff6cef681785a798d14c"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build

  resource "scripts" do
    url "https://inmon.com/bin/sflowutils.tar.gz"
    sha256 "45f6a0f96bdb6a1780694b9a4ef9bbd2fd719b9f7f3355c6af1427631b311d56"
  end

  deny_network_access!

  def install
    # IPV6_HDRINCL is not available on macOS
    inreplace "src/sflowtool.c",
              "if(setsockopt(sfConfig.netFlowOutputSocket6, IPPROTO_IPV6, IPV6_HDRINCL",
              "#ifdef IPV6_HDRINCL\n  if(setsockopt(sfConfig.netFlowOutputSocket6, IPPROTO_IPV6, IPV6_HDRINCL"
    inreplace "src/sflowtool.c",
              "    fprintf(ERROUT, \"setsockopt( IPV6_HDRINCL ) failed\\n\");\n    exit(-13);\n  }",
              "    fprintf(ERROUT, \"setsockopt( IPV6_HDRINCL ) failed\\n\");\n    exit(-13);\n  }\n#endif"

    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--disable-dependency-tracking",
                          "--prefix=#{prefix}"
    system "make"
    system "make", "install"
    (prefix/"contrib").install resource("scripts")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sflowtool -h 2>&1")

    # A 24-byte header with a zero magic number must be rejected by the pcap reader (exit -31).
    (testpath/"bad.pcap").binwrite("\0" * 24)
    output = shell_output("#{bin}/sflowtool -r bad.pcap 2>&1", 225)
    assert_match "bad.pcap not recognized as a tcpdump file", output
    assert_match "magic number = 00000000 instead of a1b2c3d4", output
  end
end
