class Hexpatch < Formula
  desc "Binary patcher and hex editor with a terminal user interface"
  homepage "https://etto48.github.io/HexPatch/"
  url "https://github.com/Etto48/HexPatch/archive/refs/tags/v1.13.2.tar.gz"
  sha256 "5399811ba7ea435d450698243319bd7844a9442300f43a5e384106bdd0f3b652"
  # The Keystone bindings are GPL-2.0 with an exception that allows the combination with AGPL-3.0.
  license all_of: ["AGPL-3.0-only", "GPL-2.0-only"]
  revision 1
  head "https://github.com/Etto48/HexPatch.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b80feedee12b95a84004481a126a2d893e226990ab0e0485f4a0d5a532b4ada6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "69f8d26d2efe05ca2a6ebfb367463eaee13952a07f35de8676f3e5f153f6c845"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6d6729444afd53fe1c15d20e5064367c0742981803067eeb0ce867f39d4d39aa"
    sha256 cellar: :any,                 arm64_linux:   "2570a0830f5f98bdeb4f301977dbcaf7d3b8a0db6518352911687cc641595609"
    sha256 cellar: :any,                 x86_64_linux:  "479061a22135193f5fec1faf459b5a0325a9134291f29c308a899e7698b9b9d7"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "keystone"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--no-default-features", *std_cargo_args(features: "use_system_keystone")

    # The bindings are linked into the binary, so their terms have to come with it.
    {
      "hexpatch-keystone"     => "COPYING",
      "hexpatch-keystone-sys" => "keystone/EXCEPTIONS-CLIENT",
    }.each do |crate, file|
      crate_version = File.read("Cargo.lock")[/^name = "#{crate}"\nversion = "([^"]+)"/, 1]
      terms = Pathname(ENV.fetch("CARGO_HOME")).glob("registry/src/*/#{crate}-#{crate_version}/#{file}").first
      odie "#{crate} license not found" if terms.nil?
      (doc/"licenses"/crate).mkpath
      cp terms, doc/"licenses"/crate
    end
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/hex-patch --version")

    (testpath/"sample.bin").binwrite [0x00, 0xDE, 0xAD, 0xBE, 0xEF].pack("C*")
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/hex-patch sample.bin") do |r, w, pid|
      read_screen = lambda do
        output << r.readpartial(4096)
        # Clearing the screen, also on exit, waits for the cursor position.
        w.write "\e[1;1R" while output.sub!("\e[6n", "")
      end
      Timeout.timeout(30) do
        read_screen.call while output.exclude?("EF")
        w.write "\u0003"
        loop { read_screen.call }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # macOS cannot reap the child while its output is unread.
      r.close
      w.close
      begin
        Process.wait(pid)
      rescue Errno::ECHILD
        nil
      end
    end
    assert_match(/DE.*AD.*BE.*EF/m, output)
    refute_match "panicked", output
  end
end
