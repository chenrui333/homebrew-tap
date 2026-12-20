class Openwiki < Formula
  desc "Generate and maintain linked Markdown documentation for a codebase"
  homepage "https://github.com/langchain-ai/openwiki"
  url "https://github.com/langchain-ai/openwiki/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "a61f7cd3916e3283b5538ebbd310cc2e4a04fa626b45615fa96632eab8a5c422"
  license "MIT"
  head "https://github.com/langchain-ai/openwiki.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b76be8a9943bca5b1c5c52e170b32a356959bb7bc05da796f1a1159048a312d1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7a88d4737ce94af6545bfb35688e57ba162f7ac045eabc988a7e900a85415e0b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1536cfcf4f5f4abb8b7e1b74be3e8b04cd84804f36d9d5c9435286ab2eb48b22"
    sha256 cellar: :any,                 arm64_linux:   "4487599b6a9305eaeb9cae5e184b9f34f1e0b6e043b8930bfb37642f56323da3"
    sha256 cellar: :any,                 x86_64_linux:  "6171c6c6828a3a37d5247538e61998640409ff474c928e3439111f24cf5413d2"
  end

  depends_on "pnpm@11" => :build
  depends_on "node"

  # pnpm downloads locked build and production dependencies during installation.
  allow_network_access! :build

  def install
    ENV.prepend_path "PATH", formula_opt_bin("pnpm@11")
    ENV["npm_config_build_from_source"] = "true"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    system "pnpm", "install", "--frozen-lockfile"
    system "pnpm", "run", "build"
    rm_r "node_modules"
    system "pnpm", "install", "--prod", "--frozen-lockfile"

    libexec.install "dist", "integrations", "skills", "node_modules", "package.json"
    bin.install_symlink libexec/"dist/cli/cli.js" => "openwiki"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"wiki/guide.md").write "# Guide\n\nSee [Overview](overview.md).\n"
    (testpath/"wiki/overview.md").write "# Overview\n"
    system bin/"openwiki", "visualize", "wiki", "--export", "site"
    graph = JSON.parse((testpath/"site/graph.json").read)
    assert_includes graph.fetch("edges"), { "source" => "guide", "target" => "overview" }
    assert_match 'data-static-export="true"', (testpath/"site/index.html").read
  end
end
