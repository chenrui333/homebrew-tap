class Tinmop < Formula
  desc "Terminal client for Gemini, Gopher, Mastodon and Pleroma"
  homepage "https://codeberg.org/cage/tinmop"
  url "https://codeberg.org/cage/tinmop/archive/v0.9.9.141421356237309504.tar.gz"
  sha256 "d2d457205382579bf14f3c45893407924b1d65bc56c57fbd41f91fafd15b704e"
  license "GPL-3.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ce89df2f646f292d5047d00ab7844148c40d870e1fdf688bfec5c7e04a155027"
    sha256 cellar: :any, arm64_linux:  "d39ead84efb75e4ac951f4c7211e9090ca48e43a9a1b1db4b3674105fe283d61"
    sha256 cellar: :any, x86_64_linux: "a7c2b95e8c24c375196ad75f8636e8e96034233fd1c0fc5328d6702ae11678ed"
  end

  # Patchelf corrupts the SBCL core that is appended to the executable.
  pour_bottle? only_if: :default_prefix

  depends_on "curl" => :build
  depends_on "gettext" => :build
  depends_on "gnupg" => :build
  depends_on "pkgconf" => :build
  depends_on "sbcl" => :build
  depends_on :linux
  depends_on "ncurses"
  depends_on "openssl@3"
  depends_on "sqlite"
  depends_on "zstd"

  # Upstream builds against these revisions, which differ from the Quicklisp releases.
  # See `CROATOAN_COMMIT` and `install_tooter` in quick_quicklisp.sh.in.
  resource "croatoan" do
    url "https://codeberg.org/McParen/croatoan/archive/d0e12f6593a7f7e40f07f4388813bdcb3614f63a.tar.gz"
    version "20251224"
    sha256 "c0679ec03b5df9c2453648b0e338b145a231ee374eda28f0a01d45795d4e7525"
  end

  resource "quicklisp" do
    url "https://beta.quicklisp.org/quicklisp.lisp"
    version "2015-01-28"
    sha256 "4a7a5c2aebe0716417047854267397e24a44d0cce096127411e9ce9ccfeb2c17"
  end

  resource "tooter" do
    url "https://codeberg.org/cage/tooter/archive/32eb8b7fa964688531744113a0bddaf3d69941fa.tar.gz"
    version "20260403"
    sha256 "64ada68a764d6525106d212e80675c14c66fb066d07e6d3dc412f51580ec531e"
  end

  deny_network_access!

  def fetch
    resource("quicklisp").stage buildpath/"quicklisp-installer"

    # Bundle the Lisp libraries from a fixed Quicklisp release, without the GUI toolkit.
    dist = "http://beta.quicklisp.org/dist/quicklisp/2026-11-29/distinfo.txt"
    systems = File.readlines("lisp-dependencies", chomp: true) - ["nodgui"]
    systems += %w[cffi-grovel cl+ssl cl-base64 flexi-streams]
    names = systems.map { |name| "\"#{name}\"" }.join(" ")
    system "sbcl", "--non-interactive", "--no-sysinit", "--no-userinit",
           "--load", "quicklisp-installer/quicklisp.lisp",
           "--eval", "(quicklisp-quickstart:install :path \"#{buildpath}/quicklisp/\" :dist-url \"#{dist}\")",
           "--eval", "(ql:bundle-systems '(#{names}) :to \"#{buildpath}/lisp-bundle/\")"
  end

  def install
    libraries = %w[ncurses openssl@3 sqlite].map { |name| formula_opt_lib(name) }.join(":")
    ENV["LD_LIBRARY_PATH"] = libraries
    %w[croatoan tooter].each { |name| resource(name).stage buildpath/"lisp-pinned"/name }
    # The first match wins, so the pinned libraries replace the bundled ones.
    ENV["CL_SOURCE_REGISTRY"] = "#{buildpath}/lisp-pinned//:#{buildpath}/lisp-bundle/software//:"

    # Without this, SBCL waits for input in its debugger when the build fails.
    inreplace "Makefile.in", "--dynamic-space-size $(DYNAMIC_MEMORY_SIZE) \\",
                             "--dynamic-space-size $(DYNAMIC_MEMORY_SIZE) --non-interactive --no-userinit \\"

    # The archive has no usable timestamps, so keep make from regenerating the build system.
    touch %w[aclocal.m4 Makefile.in configure]
    system "./configure", "--disable-gui", "--disable-silent-rules", "--sysconfdir=#{etc}", *std_configure_args
    # The recipes rely on the `echo -e` of bash.
    system "make", "SHELL=/bin/bash"
    system "make", "install", "SHELL=/bin/bash"
    libexec.install bin/"tinmop"
    (bin/"tinmop").write_env_script libexec/"tinmop", LD_LIBRARY_PATH: libraries

    # Bottles restore this copy, which patchelf does not touch.
    if build.bottle?
      cp libexec/"tinmop", prefix
      Utils::Gzip.compress(prefix/"tinmop")
    end
  end

  post_install_steps do
    install_gzipped_executable "tinmop.gz", "libexec/tinmop"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tinmop --version")

    output = shell_output("#{bin}/tinmop --script-file generate-gemlog.lisp --describe")
    assert_match "This script generates a gemlog", output
  end
end
