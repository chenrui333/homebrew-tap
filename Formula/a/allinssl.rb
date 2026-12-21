class Allinssl < Formula
  desc "All-in-one SSL certificate lifecycle management tool"
  homepage "https://allinssl.com/"
  url "https://github.com/allinssl/allinssl/archive/refs/tags/v1.1.5.tar.gz"
  sha256 "8d8c9b40f89e2f1ebd126af5f2db835472c8975293057398e6a044b0d7cead90"
  license "GPL-3.0-only"
  head "https://github.com/allinssl/allinssl.git", branch: "1.1.1"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "447eaac3941f566acf31babd97422fe0cd37d5b9f9d3319cfda06575f099d058"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cb060e06a1893e1f1fdceea87af7557fd64b6c288f2836f333bfd76b4b98c645"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cb060e06a1893e1f1fdceea87af7557fd64b6c288f2836f333bfd76b4b98c645"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ee31b9f80be65c757b58efe3cb96cee40657c8a24036c4115b691ef31c18aaf2"
    sha256 cellar: :any,                 x86_64_linux:  "cfb76cfa5e6be801bb08d132cf75448377d77287c3ed0b181947f3df4a9f27e4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd"
  end

  test do
    assert_match "Restarting ALLinSSL...", shell_output("#{bin}/allinssl 3")
    assert_match "无效的命令", shell_output("#{bin}/allinssl 16")
  end
end
