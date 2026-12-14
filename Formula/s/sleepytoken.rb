class Sleepytoken < Formula
  desc "Schedule overnight tasks for AI coding agents"
  homepage "https://github.com/erkamyaman/sleepytoken"
  url "https://github.com/erkamyaman/sleepytoken/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "89ba9e43ec1df7c8c1db6a8f6fd54d25204723c62125e08ce08e9fa3a83f840d"
  license "MIT"
  head "https://github.com/erkamyaman/sleepytoken.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cebbebf1bf9e607b40cfc39f5e3582d031b59562a6eb3ca1904c8d281780f1f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "979605cb4e7e3fcab28df159c23031807bac4b55ff51b9600fd113777e2f0827"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "93488fd53368275752c0216e9da07e347e5f58ad338225ebc024bac11b0dd269"
    sha256 cellar: :any,                 arm64_linux:   "7d85dd725563467192dd923e90adbc84932eb6816560595bc1c8635d90141a08"
    sha256 cellar: :any,                 x86_64_linux:  "218fe7220b6ab222b5df240091d438aeebb22c62e50ce6577ab694f468f14207"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sleepytoken --version")

    ENV["SLEEPYTOKEN_HOME"] = testpath
    system bin/"sleepytoken", "pin", "Review the changelog"
    assert_equal "- Review the changelog\n", (testpath/"queue.md").read
  end
end
