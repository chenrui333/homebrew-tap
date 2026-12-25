class Nnd < Formula
  desc "Fast TUI debugger for native code on Linux"
  homepage "https://github.com/al13n321/nnd"
  url "https://github.com/al13n321/nnd/archive/refs/tags/v0.80.tar.gz"
  sha256 "034e06697f06a7507f22e0433d55a8e687c9028bb229efc2c32f3f36c5925eae"
  license "Apache-2.0"
  head "https://github.com/al13n321/nnd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "95f5b6d14c9cd57244ac1fd83aeddbcf92bbbf2112931572906561ffaf5df9ee"
    sha256 cellar: :any, x86_64_linux: "ee60d9f4a799735d7c54bbe75cf7bcfc8e1922875d79145db01c68bd5838b111"
  end

  depends_on "rust" => :build
  depends_on arch: :x86_64
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "nnd v#{version}", shell_output("#{bin}/nnd --version")

    (testpath/"hello.c").write <<~C
      int add(int a, int b) { return a + b; }
      int main(void) { return add(1, -1); }
    C
    system ENV.cc, "-g", "-O0", "hello.c", "-o", "hello"
    output = shell_output("#{bin}/nnd --load-symbols #{testpath}/hello 2>&1")
    assert_match "deallocation took", output
    refute_match "error:", output

    output = shell_output("#{bin}/nnd --load-symbols #{testpath}/hello.c 2>&1")
    assert_match "error:", output
    refute_match "panicked", output
  end
end
