class Openwiki < Formula
  desc "Generate and maintain linked Markdown documentation for a codebase"
  homepage "https://github.com/langchain-ai/openwiki"
  url "https://github.com/langchain-ai/openwiki/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "127522b272b94670c95f294addf6af17b2cf0f860e2b03a4be9f7bc43e977e12"
  license "MIT"
  head "https://github.com/langchain-ai/openwiki.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "62a6fcf33644167a8b331791c6d5f61e3caffc91f15ad6489d7e5cc224519541"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2a6c679c43689c1c893e5ad52ab39a48413ae52fc9a0f02c8958a97bba0473ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1096cd7f7194f0b9a319cdbbb803658fb2f4b45f67539afdf2d720df14867e05"
    sha256 cellar: :any,                 arm64_linux:   "dd8111aba2cad7fd04f49ffe0fbe04b7b0950e4ed2f857157b65741babf513eb"
    sha256 cellar: :any,                 x86_64_linux:  "534eb5f67752737189b062ac549e6d39149542e3c205941ee3d0c25891ec4b1f"
  end

  depends_on "pnpm@11" => :build
  depends_on "node"

  deny_network_access!

  def fetch
    ENV.prepend_path "PATH", formula_opt_bin("pnpm@11")
    # Nested pnpm commands must reuse the verified package manager and dependency store offline.
    Pathname("pnpm-workspace.yaml").open("a") { |file| file.puts "\nstoreDir: ./pnpm-store" }
    system "pnpm", "fetch", "--frozen-lockfile", "--ignore-scripts"
    rm_r "node_modules" if (buildpath/"node_modules").exist?
  end

  def install
    ENV.prepend_path "PATH", formula_opt_bin("pnpm@11")
    ENV["npm_config_build_from_source"] = "true"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    system "pnpm", "install", "--offline", "--frozen-lockfile"
    system "pnpm", "run", "build"
    rm_r "node_modules"
    system "pnpm", "install", "--prod", "--offline", "--frozen-lockfile"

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
