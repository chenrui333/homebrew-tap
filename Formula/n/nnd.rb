class Nnd < Formula
  desc "Fast TUI debugger for native code on Linux"
  homepage "https://github.com/al13n321/nnd"
  url "https://github.com/al13n321/nnd/archive/refs/tags/v0.80.tar.gz"
  sha256 "034e06697f06a7507f22e0433d55a8e687c9028bb229efc2c32f3f36c5925eae"
  license "Apache-2.0"
  head "https://github.com/al13n321/nnd.git", branch: "main"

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
