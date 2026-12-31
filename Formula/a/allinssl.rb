class Allinssl < Formula
  desc "All-in-one SSL certificate lifecycle management tool"
  homepage "https://allinssl.com/"
  url "https://github.com/allinssl/allinssl/archive/refs/tags/v1.1.6.tar.gz"
  sha256 "59ba53e2fc35a4d79ceebe643702b5c8a339c79b9e15283aeeb52a26246f4bd1"
  license "AGPL-3.0-only"
  head "https://github.com/allinssl/allinssl.git", branch: "1.1.1"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5c051f57557d5dd5460867be9906a6f2498e3678b05deb8c91aedea191b45f28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e3fe80245df8964e37dab84bd021ba3a48f85b901747048bf569f72237ade823"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e3fe80245df8964e37dab84bd021ba3a48f85b901747048bf569f72237ade823"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "32d0d183894794c01a0d045374fe0041a9b49d3f11407a351be8d82df36012e5"
    sha256 cellar: :any,                 x86_64_linux:  "077e0344b83dfd457014e894654d297b9f34d317785efb9aa67fac33487a9987"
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
