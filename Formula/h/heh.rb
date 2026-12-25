class Heh < Formula
  desc "Terminal UI to edit bytes by the nibble"
  homepage "https://github.com/ndd7xv/heh"
  url "https://github.com/ndd7xv/heh/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "d76085b66ae05621d546000922a6dde581ac6d3df616c0682d6f47ec0a6f32a7"
  license "MIT"
  head "https://github.com/ndd7xv/heh.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "41f5116a12e5e44d01f6d29c01d30b7594b75bf39a9d5aaf91ccfbe45ec8eacd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d0da93b00897a113556f26ace8a2a9925cdb3b751d55bdecbe4f0e1a5ec22e76"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6eadec98b19d7b5c11f2b05326d7cab35efee0f100da2a257a307a2d01aa5f46"
    sha256 cellar: :any,                 arm64_linux:   "172a5f94e427f6e1e244bca1b99f700a1d5fe711a7bdfbfeef89108764cf2fed"
    sha256 cellar: :any,                 x86_64_linux:  "68481cae3bee7a98fff4361c68d45a69a39a70f26be66ea2b683ebb86f7d831c"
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
    require "pty"
    require "timeout"

    (testpath/"data.bin").write "brew"

    # heh refuses to run, even for `--version`, unless stdout is a terminal.
    run_heh = lambda do |args|
      output = +""
      PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 40; exec #{bin}/heh #{args}") do |r, _w, pid|
        Timeout.timeout(30) do
          loop { output << r.readpartial(4096) }
        rescue EOFError, Errno::EIO
          nil
        ensure
          begin
            Process.kill("TERM", pid)
          rescue Errno::ESRCH
            nil
          end
        end
      end
      output
    end

    assert_match version.to_s, run_heh.call("--version")
    assert_match "The specified offset (16) is too large! (must be less than 4)",
                 run_heh.call("--offset 0x10 data.bin")
  end
end
