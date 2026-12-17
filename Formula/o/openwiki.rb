class Openwiki < Formula
  desc "Generate and maintain linked Markdown documentation for a codebase"
  homepage "https://github.com/langchain-ai/openwiki"
  url "https://github.com/langchain-ai/openwiki/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "b9b8fa9533dfafcd1f7ade20371d826ca4cbf3c79f79472d69d90d97677ba663"
  license "MIT"
  head "https://github.com/langchain-ai/openwiki.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ccdd185aa83672aca3437d6e21e1753d6e6f7e5ca010c61817cb3663d5aca6de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "35bc739410f0e11391ebe3ad1dc79832d997b7787b71488da0af4bfa07656691"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9d425153c65b749ac4290d91a2ac82ca81b04cb9f7efcf0a81e2edf3844e3dc1"
    sha256 cellar: :any,                 arm64_linux:   "70f1a4c584137e132f572665c7fc887c22e022dff319eb045f913da5322e11d2"
    sha256 cellar: :any,                 x86_64_linux:  "fd6862c67cf6587fcd6a15cbe70c806351e96383d1048aace62ac9b84e00e725"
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
