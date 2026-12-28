class Tracexec < Formula
  desc "Trace execve and pre-exec behavior and launch debuggers"
  homepage "https://tracexec.kxxt.dev"
  url "https://github.com/kxxt/tracexec/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "966b76722ccc7304be7f48f89b546e3dc6653f72d58aeb1ed647e7062f389852"
  license "GPL-2.0-or-later"
  revision 1
  head "https://github.com/kxxt/tracexec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6b0b8efb7416b261642397bdcaf4ca9e344d9f49c31351972617fb0efca9cd05"
    sha256 cellar: :any, arm64_linux:  "d49a9cd41f21c6a546a9c5fda4669bfa9b452a2e264adf33ba031510deee7b48"
    sha256 cellar: :any, x86_64_linux: "9e1a67e501b2b9220d4bf35bc9186447bb41b727dee5dc17ecaafd112a998b2a"
  end

  depends_on "linux-headers@6.8" => :build
  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "elfutils"
  depends_on "libbpf"
  depends_on "libseccomp"
  depends_on :linux
  depends_on "zlib-ng-compat"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # This only names cross linkers that Homebrew does not provide.
    rm ".cargo/config.toml"

    ENV["CLANG"] = formula_opt_bin("llvm")/"clang"
    ENV["BPF_CFLAGS"] = "-isystem #{formula_opt_include("linux-headers@6.8")} -I#{formula_opt_include("libbpf")}"
    system "cargo", "install", "--bin=tracexec", "--no-default-features",
                               *std_cargo_args(features: "recommended")
    generate_completions_from_executable(bin/"tracexec", "generate-completions")
    # `tracexec` looks for themes in `../share/tracexec/themes`, relative to its executable.
    pkgshare.install "themes"
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/tracexec --version")

    system bin/"tracexec", "collect", "--no-foreground", "--format", "json", "--output", "trace.json",
                           "--", "/bin/sh", "-c", "exec /bin/echo homebrew"
    events = JSON.parse((testpath/"trace.json").read).fetch("events")
    assert_equal ["/bin/sh", "/bin/echo"], events.map { |event| event.fetch("filename") }
    assert_equal ["/bin/echo", "homebrew"], events.last.dig("argv", "value")

    # Look for the title color of the bundled Nord theme.
    title_color = "38;2;236;239;244"
    output = +""
    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
                          "stty rows 40 cols 120; exec #{bin}/tracexec tui --theme nord.toml -- /bin/echo homebrew")
    begin
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?(title_color)
      end
    rescue EOFError, Errno::EIO, Timeout::Error
      nil
    ensure
      Process.kill "KILL", pid
      r.close
      w.close
      Process.wait pid
    end
    refute_match "Theme file 'nord.toml' not found", output
    assert_match title_color, output
  end
end
