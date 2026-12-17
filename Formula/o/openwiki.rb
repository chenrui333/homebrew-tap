class Openwiki < Formula
  desc "Generate and maintain linked Markdown documentation for a codebase"
  homepage "https://github.com/langchain-ai/openwiki"
  url "https://github.com/langchain-ai/openwiki/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "b9b8fa9533dfafcd1f7ade20371d826ca4cbf3c79f79472d69d90d97677ba663"
  license "MIT"
  head "https://github.com/langchain-ai/openwiki.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    manifest_sha256 "fc4dcb02b5b3b3c5e20b9dab6b4f4aaf2c61605422fa3515ddaca612b3539b0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f3fb5c0b572283b7729bef200c6622c2a077c17c6e7647fcc459ffa1c45d831a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "340fa7865bb1c0c9daf4a43380304916d8866172f6ea01ed339e8c457d6fed0f"
    sha256 cellar: :any,                 arm64_linux:   "6cb05ad2cf4ed5889182b494b228bf11a3146fb529aeb393675f99033f0ebf3c"
    sha256 cellar: :any,                 x86_64_linux:  "049a4828843885eb871a13f26e61aee385b128e7b3d8792b8e2837cc11cb9163"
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
