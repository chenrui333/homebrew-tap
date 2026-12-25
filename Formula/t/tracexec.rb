class Tracexec < Formula
  desc "Trace execve and pre-exec behavior and launch debuggers"
  homepage "https://tracexec.kxxt.dev"
  url "https://github.com/kxxt/tracexec/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "966b76722ccc7304be7f48f89b546e3dc6653f72d58aeb1ed647e7062f389852"
  license "GPL-2.0-or-later"
  head "https://github.com/kxxt/tracexec.git", branch: "main"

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
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tracexec --version")

    system bin/"tracexec", "collect", "--no-foreground", "--format", "json", "--output", "trace.json",
                           "--", "/bin/sh", "-c", "exec /bin/echo homebrew"
    events = JSON.parse((testpath/"trace.json").read).fetch("events")
    assert_equal ["/bin/sh", "/bin/echo"], events.map { |event| event.fetch("filename") }
    assert_equal ["/bin/echo", "homebrew"], events.last.dig("argv", "value")
  end
end
