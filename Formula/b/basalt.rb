class Basalt < Formula
  desc "TUI for managing Obsidian vaults and notes"
  homepage "https://github.com/erikjuhani/basalt"
  url "https://github.com/erikjuhani/basalt/archive/refs/tags/basalt/v0.14.0.tar.gz"
  sha256 "1619c9fbb756d5d8f7eb89389fbd8ad03baec523ddf91fb187aaf99f562e9287"
  license all_of: ["GPL-3.0-or-later", "Apache-2.0"]
  head "https://github.com/erikjuhani/basalt.git", branch: "main"

  livecheck do
    url :stable
    regex(%r{^basalt/v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e9b494f04894821453e48de9eb67ee4f65d4de164d5d3b13a42f408a7d9688ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5ab1dc50ba5650a37e05cf5a6e4f4a1777378ad296ff2f9f74714b333d30ae26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0ca825e0d17fcc44c3377d07ef8eed4304cad482e700bc06b800ce3d71b60703"
    sha256 cellar: :any,                 arm64_linux:   "11fcfc31471c51aef3654ca1e8168f80cf915a3eec7f2f6da1b6bff28d945383"
    sha256 cellar: :any,                 x86_64_linux:  "41675d97567c869fb5498c91454c2e8180415fb070aeeeea9319feef775529b8"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "basalt")
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/basalt --version")

    (testpath/"vault/BrewNote.md").write "# Homebrew\n"
    env = { "BASALT_EXP_VAULT_PATH" => (testpath/"vault").to_s, "BASALT_EXP_IMAGE_HALFBLOCKS" => "1" }
    output = +""
    PTY.spawn(env, "/bin/sh", "-c", "stty cols 120 rows 40; exec #{bin}/basalt") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("BrewNote")

          w.write "q"
          break
        end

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
    assert_match "BrewNote", output
    refute_match "panicked", output
  end
end
