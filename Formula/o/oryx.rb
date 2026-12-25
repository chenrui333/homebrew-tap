class Oryx < Formula
  desc "TUI for sniffing network traffic using eBPF"
  homepage "https://github.com/pythops/oryx"
  url "https://github.com/pythops/oryx/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "70a984ce34e328d012789e18d619daab6577703f187b94418ca13b084ecf9b14"
  license "GPL-3.0-only"
  head "https://github.com/pythops/oryx.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "73803132c65fb7f0be207cff8baf983d982c071ec0a427dbc545f1a7258fa001"
    sha256 cellar: :any, arm64_linux:  "f077f39c3cee5faf5f4782857fa1f6310072263d3ec5abe3ed22c3eac54cc70f"
    sha256 cellar: :any, x86_64_linux: "de9e07164397b62c22a88fcef79da55afa1f8a4a6ae08ec927ed600ca61f2f3a"
  end

  # The linker must use the same LLVM as the Rust compiler.
  depends_on "llvm" => :build
  depends_on "rust" => :build
  depends_on :linux

  resource "bpf-linker" do
    url "https://static.crates.io/crates/bpf-linker/bpf-linker-0.13.0.crate"
    sha256 "998bea250d009a4719ed16ab6d772d519b77b031a0261e69223a35013972594b"
  end

  deny_network_access!

  # The eBPF program rebuilds `core` with unstable Cargo features and must not
  # inherit CPU flags for the host.
  def ebpf_env
    { "RUSTC_BOOTSTRAP" => "1", "HOMEBREW_RUSTFLAGS" => nil }
  end

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    cd "oryx-ebpf" do
      with_env(ebpf_env) { system "cargo", "fetch", "--locked" }
    end

    resource("bpf-linker").stage buildpath/"bpf-linker"
    # Keep the crate out of the surrounding Cargo workspace.
    (buildpath/"bpf-linker/Cargo.toml").open("a") { |f| f.puts "\n[workspace]" }
    cd "bpf-linker" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    # The shared crate enables this nightly feature without using it.
    # TODO: Remove once upstream drops the attribute from `oryx-common`.
    inreplace "oryx-common/src/lib.rs", "#![feature(trivial_bounds)]\n", ""

    with_env(LLVM_PREFIX: formula_opt_prefix("llvm")) do
      system "cargo", "install", *std_cargo_args(root: buildpath/"tools", path: "bpf-linker")
    end
    ENV.prepend_path "PATH", buildpath/"tools/bin"

    ENV["CARGO_NET_OFFLINE"] = "true"
    with_env(ebpf_env) { system "cargo", "xtask", "build-ebpf", "--release" }
    system "cargo", "install", *std_cargo_args(path: "oryx-tui")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oryx --version")

    # Capturing traffic requires root, but filters are validated first.
    output = shell_output("#{bin}/oryx --transport tcp,quic 2>&1", 2)
    assert_match "invalid value 'quic' for '--transport", output
    assert_match "possible values: tcp, udp, sctp, all", output
    refute_match "panicked", output
  end
end
