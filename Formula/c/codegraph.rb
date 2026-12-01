class Codegraph < Formula
  desc "Local code intelligence and knowledge graph for AI coding agents"
  homepage "https://github.com/colbymchenry/codegraph"
  url "https://github.com/colbymchenry/codegraph/archive/refs/tags/v1.6.7.tar.gz"
  sha256 "268bceedeac62d145b7ab62a4bab66baa8cf83ddaea12867d80db8af49fa8cec"
  license "MIT"
  head "https://github.com/colbymchenry/codegraph.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c50d412df7a050f3e89b59f14eb1d52de8e5114f0d028bc6a8b603e2e39ff853"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ca4424772b93c6f97914bb6819d1d2d47da9b1a8be6c73dfab24121440339cda"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8ba39693828c00ab0a853a07807a8ea2012c7969728ddf643827b4be820bdae4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2fbdeaf510d90a35d5237b223b0fee2a9749803f288584ab0284c3748e24ec5d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "16192fea8c389b06bd5c52a5806c1171410b8b94bbfac5a52cc2457a8bdf0792"
  end

  # Upstream blocks Node >=25 because its tree-sitter WASM grammars can crash V8.
  depends_on "node@24"

  deny_network_access!

  def fetch
    args = std_npm_args(prefix: false)
    ENV.prepend_path "PATH", formula_opt_bin("node@24")
    system formula_opt_bin("node@24")/"npm", "ci", *args
    system formula_opt_bin("node@24")/"npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    args = std_npm_args(prefix: false)
    ENV.prepend_path "PATH", formula_opt_bin("node@24")
    npm = formula_opt_bin("node@24")/"npm"
    system npm, "ci", "--offline", *args
    system npm, "run", "build"
    system npm, "install", "--offline", *std_npm_args
    ui_link = libexec/"lib/node_modules/@colbymchenry/codegraph/node_modules/@colbymchenry/codegraph-ui"
    rm ui_link if ui_link.symlink?

    (bin/"codegraph").write_env_script libexec/"bin/codegraph", PATH: "#{formula_opt_bin("node@24")}:$PATH"
  end

  test do
    ENV["CODEGRAPH_TELEMETRY"] = "0"
    assert_match version.to_s, shell_output("#{bin}/codegraph --version")

    project = testpath/"project"
    project.mkpath
    (project/"greeting.ts").write <<~TYPESCRIPT
      export function homebrewGreeting(name: string): string {
        return `Hello, ${name}!`;
      }
    TYPESCRIPT
    system bin/"codegraph", "init", project, "--yes"
    status = JSON.parse(shell_output("#{bin}/codegraph status #{project} --json"))
    assert_equal true, status.fetch("initialized")
    assert_equal 1, status.fetch("fileCount")
    results = JSON.parse(shell_output("#{bin}/codegraph query homebrewGreeting --path #{project} --json"))
    assert_equal "homebrewGreeting", results.first.fetch("node").fetch("name")
  end
end
