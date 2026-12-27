class ClaudeCodeGenericHooks < Formula
  desc "Generic hooks for Claude Code"
  homepage "https://www.npmjs.com/package/claude-code-generic-hooks"
  url "https://registry.npmjs.org/claude-code-generic-hooks/-/claude-code-generic-hooks-0.1.13.tgz"
  sha256 "f0b9d95daab6c4be59fdfb6ff55ede58cd816f07e22ca0e8e8d5ae152341bec6"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "905e84bb2fd05ebad11c66ab284d8db2b94ee37680fb8997641be785852b817b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "458d60a39018044b1378ec8f2b5de320f54ec1ac214e28e0d41e30398dd47179"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "764e574aa13f64e5b75c53380dbfa9715482b9bb34e1042768a63642b266a9cf"
    sha256 cellar: :any,                 arm64_linux:   "38d324ea8ce2d5279d99ae7e1c9451c277a9f5fbe3b14c38ce02ae4f029a7b3c"
    sha256 cellar: :any,                 x86_64_linux:  "f320dfd6840ed9f3060d3efea15944b7205f35ac73ce0711fd89d9c1188154d1"
  end

  depends_on "node@24" # better-sqlite3 only works with the Node.js version that it was built for

  deny_network_access!

  def prepare_package_json
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.delete("devDependencies")
    (buildpath/"package.json").atomic_write(JSON.pretty_generate(package_json))
  end

  def fetch
    prepare_package_json
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
    rm_r buildpath/"npm-fetch"
  end

  def install
    # patch version
    inreplace "dist/cli.js", "0.1.12", version.to_s

    prepare_package_json
    ENV.prepend_path "PATH", formula_opt_bin("node@24")
    ENV.prepend_path "PATH", formula_opt_libexec("node@24")/"bin"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node@24")
    system "npm", "install", "--offline", *std_npm_args(ignore_scripts: false)
    (bin/"claude-code-generic-hooks").write_env_script libexec/"bin/claude-code-generic-hooks",
                                                      PATH: "#{formula_opt_bin("node@24")}:$PATH"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/claude-code-generic-hooks --version")

    output = shell_output("#{bin}/claude-code-generic-hooks activity 2>&1", 1)
    assert_match "Track activity start and stop events", output

    output = pipe_output("#{bin}/claude-code-generic-hooks store test.db 2>&1", '{"tool":"brew"}', 0)
    assert_match "Stored entry with ID", output
  end
end
