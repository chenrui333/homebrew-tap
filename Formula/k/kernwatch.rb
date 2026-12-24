class Kernwatch < Formula
  desc "Linux kernel observability terminal"
  homepage "https://github.com/matthart1983/kernwatch"
  url "https://github.com/matthart1983/kernwatch/archive/refs/tags/v0.5.2.tar.gz"
  sha256 "231e5dd9f6dcb0deaa6d3973443012ef3e70f1d68281e19e918c2e1f068e410b"
  license "MIT"
  head "https://github.com/matthart1983/kernwatch.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2cf95cef57e9c1f12c6f5c7e9c2e7bd14e2328d6984311d2ba6b93d459a7fbe3"
    sha256 cellar: :any, arm64_linux:  "81fef5eb40587214d1348bc35332c48401ef4b5f6c1dad7667ab659c9adf0512"
    sha256 cellar: :any, x86_64_linux: "294be32a6e82125d4740e3a574613023ddfc8fe58f18e62cb2e720b7536f789a"
  end

  depends_on "llvm" => :build
  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Rebuild the embedded probes rather than using the checked-in objects.
    rm "probes/kernwatch.bpf.o"
    rm "probes/kernwatch-aarch64.bpf.o"
    ENV["CLANG"] = formula_opt_bin("llvm")/"clang"
    system "sh", "probes/build.sh"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kernwatch --version")
    snapshot = JSON.parse(shell_output("#{bin}/kernwatch --demo --snapshot"))
    assert_equal true, snapshot.fetch("demo")
    assert_equal 32768, snapshot.fetch("mem_total")
    assert_match "NET_RX", snapshot.fetch("findings").join("\n")
  end
end
