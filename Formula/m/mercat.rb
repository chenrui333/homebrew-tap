class Mercat < Formula
  desc "Render Markdown and Mermaid diagrams in the terminal"
  homepage "https://github.com/tawago/mercat"
  url "https://github.com/tawago/mercat/archive/refs/tags/v0.3.9.tar.gz"
  sha256 "36606e60e0247b49374f8a46c2f7ad707e2f91fd987945716d218c6f7f5889e6"
  license "GPL-3.0-or-later"
  head "https://github.com/tawago/mercat.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fe17de3920555f09dab32682db3aa1195ac14b4bf5dcdf9d19758c4af1c866a5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "294ede7b865e90cebec4c99e4cc41325c3d64c5975ec892d53cf89b5815b2c31"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c20c887e5f33e24192b9a8e0723d382106d92d0a2c00877b8f9e4c81ddb485d5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "055b8f67afca5d69fe1a633c174aabd7530d05273a98182e135469e090e92571"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3867f8b34099a9cfda431dce3a12790bb3d1b57b13aed9176fc36e75e7063f0c"
  end

  depends_on "zig" => :build

  deny_network_access!

  def fetch
    ENV["ZIG_GLOBAL_CACHE_DIR"] = (buildpath/"zig-cache").to_s
    system "zig", "build", "--fetch=all"
    # Lazy dependencies also have their own pinned source dependency closures.
    cache = Pathname(ENV.fetch("ZIG_GLOBAL_CACHE_DIR"))
    fetched = []
    loop do
      urls = cache.glob("p/*/build.zig.zon").flat_map { |zon| zon.read.scan(/\.url\s*=\s*"([^"]+)"/).flatten }
      urls = urls.uniq - fetched
      break if urls.empty?

      urls.each { |url| system "zig", "fetch", url }
      fetched.concat(urls)
    end
  end

  def install
    ENV["ZIG_GLOBAL_CACHE_DIR"] = (buildpath/"zig-cache").to_s
    system "zig", "build", *std_zig_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mercat --version")
    output = pipe_output(bin/"mercat", "flowchart LR\n  Alpha-->Beta\n", 0)
    assert_match "Alpha", output
    assert_match "Beta", output
    assert_match "Offline heading", pipe_output(bin/"mercat", "# Offline heading\n\nHello Homebrew.\n", 0)
  end
end
