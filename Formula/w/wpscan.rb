class Wpscan < Formula
  desc "WordPress security scanner"
  homepage "https://wpscan.com"
  url "https://github.com/wpscanteam/wpscan/archive/refs/tags/v4.2.1.tar.gz"
  sha256 "31c1c6ff21a0abf7cdb2b1390372ff0028f720c5d3a4cd4878cb5ba3ca7e6bbb"
  license :cannot_represent # Source is public, commercial use requires a paid license
  revision 1
  head "https://github.com/wpscanteam/wpscan.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "62932d11caaac8000bfc808decc019e7e3e5fca3132fdb7b91c18dce525bc7be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c2f93bf75a7e803704d340042785440af58a8abc238c6000d754b2584e6b5286"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ce38d5301fb38180240ef29667e64c1ae655853187762e65280b64d902d796ea"
    sha256 cellar: :any,                 arm64_linux:   "b4ade5cb2f0d0f537660e938193f413608a5e3beba1583666c00d90a8381ecdf"
    sha256 cellar: :any,                 x86_64_linux:  "c94b7381fcb0d4cad71f298e45ace30ef7a31595b21466d5955e0582eab9cf18"
  end

  depends_on "ruby" # Some gems require >= ruby 2.7
  depends_on "xz" # for liblzma

  on_linux do
    depends_on "libffi"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Cache the gemspec's runtime dependencies. A hand-maintained resource list no longer
    # satisfied wpscan 4.x (missing `ferrum`, `ostruct`, `fiddle`; needs `activesupport >= 7.1`).
    ENV["GEM_HOME"] = buildpath/".bundle-gems"
    ENV["BUNDLE_WITHOUT"] = "development"
    # Keep source gems so native extensions build against Homebrew libraries.
    ENV["BUNDLE_FORCE_RUBY_PLATFORM"] = "1"
    system "bundle", "cache", "--no-install"
    rm_r buildpath/".bundle-gems"
  end

  def install
    ENV["GEM_HOME"] = libexec

    # Install every gem cached by `fetch` into libexec, even if the Ruby install already has a copy.
    Dir["vendor/cache/*.gem"].each do |gem|
      args = ["--local", "--ignore-dependencies", "--no-document", gem]
      # Fix segmentation fault on Apple Silicon
      # Ref: https://github.com/ffi/ffi/issues/864#issuecomment-875242776
      args += ["--", "--enable-libffi-alloc"] if File.basename(gem).start_with?("ffi-") && OS.mac? && Hardware::CPU.arm?
      system "gem", "install", *args
    end

    system "gem", "build", "wpscan.gemspec"
    system "gem", "install", "--local", "--ignore-dependencies", "--no-document", "wpscan-#{version}.gem"
    bin.install libexec/"bin/wpscan"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])

    # Avoid references to the Homebrew shims directory
    if OS.mac?
      libexec.glob("extensions/**/mkmf.log").each do |log|
        inreplace log, Superenv.shims_path.to_s, "<**Reference to the Homebrew shims directory**>",
                  audit_result: false
      end
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wpscan --version")

    # `--update` downloads the vulnerability database; without it a scan stops before sending any request.
    output = shell_output("#{bin}/wpscan --url http://example.com --no-update 2>&1", 4)
    assert_match "Update required, you can not run a scan if a database file is missing.", output
  end
end
