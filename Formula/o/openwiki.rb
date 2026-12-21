class Openwiki < Formula
  desc "Generate and maintain linked Markdown documentation for a codebase"
  homepage "https://github.com/langchain-ai/openwiki"
  url "https://github.com/langchain-ai/openwiki/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "a61f7cd3916e3283b5538ebbd310cc2e4a04fa626b45615fa96632eab8a5c422"
  license "MIT"
  head "https://github.com/langchain-ai/openwiki.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2b98ae7cd69d16057c09a71dbefa34bdb90291e9f786649f3122e5c647cba5ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c92d5486b7fd97a63f4ee8aa43c284084eef1b00db256df56f94dbaa3153cb28"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "57ef00939923c6c9d41a63d954936f3ada93fca18e3caeb3021ac035cba0866f"
    sha256 cellar: :any,                 arm64_linux:   "9325325fb9259de363b4da25e67649fe7a6ff6f58c2b3491fd7deaefb5b0c684"
    sha256 cellar: :any,                 x86_64_linux:  "3a8b8c019cbf167b856c94649762349c46df79f5bc5f7a34df71bc4a1fe15019"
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
