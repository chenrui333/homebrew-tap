class Psq < Formula
  desc "Lightweight postgres monitor for the terminal"
  homepage "https://github.com/benjaminsanborn/psq"
  url "https://github.com/benjaminsanborn/psq/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "ccd4b471b4578e02f34b04d4cbb1a91c67c74b50b172d556f9a281b0ece04c32"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2e801342abafa3079dd067a1dfde44cab15e458ed9ad228750cbd3ed9f4868ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "03de1d640ca7225a2b9eeff043f47f523549ca75e605f7fdbebc7df0af4edaa3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "03de1d640ca7225a2b9eeff043f47f523549ca75e605f7fdbebc7df0af4edaa3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "bcf6d338d830682d44ec17c94cf5c230b28f3ccbfefce6bb098e34c0dd053d22"
    sha256 cellar: :any,                 x86_64_linux:  "a20f98a924ba9aa5560cf626839399282944aba14b9f530041c999e1cfa1065a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    # Fails in Linux CI with `/dev/tty: no such device or address`
    return if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    begin
      output_log = testpath/"output.log"
      pid = spawn bin/"psq", testpath, [:out, :err] => output_log.to_s
      sleep 1
      assert_match "Initializing", output_log.read
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
