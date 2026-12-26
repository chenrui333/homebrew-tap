class CargoSelector < Formula
  desc "Cargo subcommand to select and run binary or example targets"
  homepage "https://github.com/lusingander/cargo-selector"
  url "https://github.com/lusingander/cargo-selector/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "cc22bbdcdff45169a3e11d74fa4fe995ec68e9082a9225f7c8c8722b4a2a11b0"
  license "MIT"
  head "https://github.com/lusingander/cargo-selector.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "98ac2288aca34dec6fc726dc66b822e1a193c4cd08873849954b6feb205c6be3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "652ead5f6cd0678f9e72c383cf0eecfd4494c872ab538a05c5985a1cf3d207c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "97dc931d2423cce150ae6361990a54bc6300445c7d8de0cfedd5cfd64df78f52"
    sha256 cellar: :any,                 arm64_linux:   "fda2255c17245f3834f3a52e9d9435492efd64b9f2238a4fed12cc4d3491ef9d"
    sha256 cellar: :any,                 x86_64_linux:  "e6c9d603753d19a296cd1a85ec59e18539c73822d755b6c24487ad6592114f53"
  end

  depends_on "rust" => [:build, :test]

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/cargo-selector selector --version")

    # Use the brewed cargo; a rustup shim on PATH would try to download a toolchain.
    ENV.prepend_path "PATH", formula_opt_bin("rust")
    (testpath/"Cargo.toml").write <<~TOML
      [package]
      name = "brewed"
      version = "0.1.0"
      edition = "2021"
    TOML
    (testpath/"src").mkpath
    (testpath/"src/main.rs").write "fn main() {}\n"
    (testpath/"examples").mkpath
    (testpath/"examples/bottled.rs").write "fn main() {}\n"

    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/cargo-selector selector --kind example") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("examples/bottled.rs")
        w.write "\u0003"
        loop { output << r.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # macOS cannot reap a killed child while its PTY output is unread.
      r.close
      w.close
      Process.wait(pid)
    end

    assert_match "examples/bottled.rs", output
    refute_match "src/main.rs", output
  end
end
