class Mercat < Formula
  desc "Render Markdown and Mermaid diagrams in the terminal"
  homepage "https://github.com/tawago/mercat"
  url "https://github.com/tawago/mercat/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "57ec66119334548f08039b62ccb98e0cf135b9e3daabc8b92a90f56286ba54ae"
  license "GPL-3.0-or-later"
  head "https://github.com/tawago/mercat.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e4c554bd405adcc1ae17caeb2fd8cff3c7b2ce8e0792f5953707664a4f7d8882"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "759ad3572b7b7942f2512bf01acf1ff1d68e57b0636be519ce68dc0b2dc8b150"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0bc84d94ffc420736e4749516fb3c0c25d74e2d6bfe3a5c26a11dc31dd865403"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2519900989b035eb0e401c680a47874731cbc666010bfbd03f72cb20b57a3a76"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "c3be20408ee80d52be96bf45c6fa2b0babb88c5fa3452d9c4eda26d9563877fd"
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
