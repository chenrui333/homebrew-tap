class Zigfetch < Formula
  desc "Minimal neofetch/fastfetch like system information tool"
  homepage "https://github.com/utox39/zigfetch"
  url "https://github.com/utox39/zigfetch/archive/refs/tags/v0.32.1.tar.gz"
  sha256 "00fe91dcaa2b24bece828c2d7a79e16150180860278b8dfe4e800078f2f29fa6"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "016ac0a4e05f8562b495a22c76a6f07ac95928538e958495525a3f8c4de8056f"
    sha256               arm64_tahoe:   "8d2fbc8381059515bfab012c0fdc2239d2a39e98b513f13b108c6304d4cd9b48"
    sha256               arm64_sequoia: "ae4d4d1393eb3cb3ee927355e60e04c08edce0bd6066e5cf7a1dc1b9b51345cc"
    sha256 cellar: :any, arm64_linux:   "f91f5c3a3c97df1034c24dc379f188d961dee9147b6e65ef3aa2ceb902243845"
    sha256 cellar: :any, x86_64_linux:  "c1247c652b79882dc1392f095283c09a4cd96644890faba5ee686ac59f0ad805"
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
