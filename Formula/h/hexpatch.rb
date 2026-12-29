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
    manifest_sha256 "9c0f9fa47796280b6705688cf5f48fd27085edbfeeea007f0f51c967dc00cf76"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2ad361a03a6e8a7e52a2982673ccf878c0f8f6f74a8d7e72c748ae4c2754ba15"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8b5ad351fd3e7aa5b69f65eb2b46d003af73ec11cd4240bbb01dfd935de2655b"
    sha256 cellar: :any,                 arm64_linux:   "01c81dac209de70d84a88788a8a906afb45f44f02e9f20f96ef228f60531799a"
    sha256 cellar: :any,                 x86_64_linux:  "29d0a5d5dfecdd815938b53f7572a39fc2041e56dd6f5c9d9f24f17ce950dfed"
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
