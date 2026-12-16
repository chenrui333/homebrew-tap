class Zigfetch < Formula
  desc "Minimal neofetch/fastfetch like system information tool"
  homepage "https://github.com/utox39/zigfetch"
  url "https://github.com/utox39/zigfetch/archive/refs/tags/v0.32.2.tar.gz"
  sha256 "8b1e690c9f2c83ad76f360be1dc4c200a259150f59b29de01b8d658931658b2b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6c0011b15e27587b7c0408fcd610789edf99177a902e5e4f5c63e78f9d6e8202"
    sha256               arm64_tahoe:   "2bbab10bf8dfbc84ee05230be1bc267d61836d4ef894ff102ca0027af2e67125"
    sha256               arm64_sequoia: "03d7cbc23a52c3d4bad91e8e366ff7d7a0f90bef6c651e317e7ef3f690f173ee"
    sha256 cellar: :any, arm64_linux:   "bfd6cf8231280ff59908af2c279c360098a3c08cb67119dc4d0e14ea25d36581"
    sha256 cellar: :any, x86_64_linux:  "bc5bfb9342c7ac1bda79beab15ab7a95afe0dc527c906f1294cc78295ad8e574"
  end

  depends_on "pkgconf" => :build
  depends_on "zig" => :build

  on_linux do
    depends_on "pciutils" # provides libpci.so and pci/pci.h
  end

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch"
  end

  def install
    if OS.linux?
      # translate-c only links `pci` on the module, so expose its headers via Zig's native include paths
      ENV.append_path "C_INCLUDE_PATH", formula_opt_include("pciutils")

      # TODO: Remove when upstream again treats /proc and /sys read sizes as upper bounds.
      # Regression: https://github.com/utox39/zigfetch/commit/e518560ee7db13599c2af58818fe1bce2d6f934e
      inreplace "src/utils.zig", "return error.ShortRead;", "return gpa.realloc(file_buf, read);"
    end

    system "zig", "build", *std_zig_args(release_mode: :fast)
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.

    with_env(
      "LANG"         => "C.UTF-8",
      "SHELL"        => "/bin/bash",
      "TERM_PROGRAM" => "Homebrew",
      "USER"         => "brewtest",
    ) do
      if OS.mac?
        output = shell_output("#{bin}/zigfetch 2>&1 || true")
        assert_match(/brewtest|error: (EnvironmentVariableMissing|NotAppleARMIODevice)/, output)
      else
        output = shell_output(bin/"zigfetch")
        assert_match "brewtest", output
        assert_match "Shell:\e[0m bash", output
        assert_match "Terminal:\e[0m Homebrew", output
      end
    end

    # rchen@rchen
    # -----------
    # OS: macOS 15.7
    # Kernel: Darwin 24.6.0
    # Uptime: 27 days, 0 hours, 41 minutes
    # Packages: brew: 334 brew-cask: 26
    # Shell: fish, version 4.1.2
    # Cpu: Apple M4 Pro (12) @ 4.51 GHz
    # Gpu: Apple M4 Pro (16) @ 1.58 GHz
    # Ram: 40.69 / 48.00 GiB (84%)
    # Swap: 8.97 / 10.00 GiB (89%)
    # Disk (/): 393.29 / 494.38 GB (79%)
    # Local IP (en0): 10.0.0.153
    # Local IP (utun0): 172.16.0.2
    # WM: Rectangle
    # Terminal: iTerm.app
    # Locale: en_US.UTF-8
  end
end
