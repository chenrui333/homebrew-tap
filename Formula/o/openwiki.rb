class Openwiki < Formula
  desc "Generate and maintain linked Markdown documentation for a codebase"
  homepage "https://github.com/langchain-ai/openwiki"
  url "https://github.com/langchain-ai/openwiki/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "127522b272b94670c95f294addf6af17b2cf0f860e2b03a4be9f7bc43e977e12"
  license "MIT"
  head "https://github.com/langchain-ai/openwiki.git", branch: "main"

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
