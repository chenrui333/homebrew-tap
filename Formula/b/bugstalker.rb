class Bugstalker < Formula
  desc "Rust debugger for Linux x86-64"
  homepage "https://godzie44.github.io/BugStalker/"
  url "https://github.com/godzie44/BugStalker/archive/refs/tags/v0.4.10.tar.gz"
  sha256 "cf51060ab12bd2b40fb4a466ab1ccbb04bd569364e4d72e2596df17af437d3cc"
  license "MIT"
  head "https://github.com/godzie44/BugStalker.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "54d567bd6f18aff3dd2d0e0e3af50475ad59c0f54178bebd482af326ca1f94d7"
    sha256 cellar: :any, x86_64_linux: "2083eefb4078e8ae1a3c05c733798e198dbf624df63fe396df99ddbfc5584b47"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on arch: :x86_64
  depends_on :linux
  depends_on "oniguruma"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RUSTONIG_DYNAMIC_LIBONIG"] = "1"
    ENV["RUSTONIG_SYSTEM_LIBONIG"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bs --version")

    # Exchange Debug Adapter Protocol messages over stdio.
    input = %w[initialize disconnect].each_with_index.map do |command, i|
      request = JSON.generate(seq: i + 1, type: "request", command:, arguments: {})
      "Content-Length: #{request.bytesize}\r\n\r\n#{request}"
    end.join
    output = pipe_output("#{bin}/bs --dap-local", input, 0)
    assert_match '"supportsDisassembleRequest":true', output
    assert_match '"command":"disconnect"', output

    output = shell_output("#{bin}/bs ./missing-program 2>&1", 1)
    assert_match "Application error", output
    refute_match "panicked", output
  end
end
