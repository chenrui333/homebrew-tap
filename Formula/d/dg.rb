class Dg < Formula
  desc "Self-testing CLI documentation tool that generates interactive demos"
  homepage "https://deepguide.ai/"
  url "https://registry.npmjs.org/@deepguide-ai/dg/-/dg-3.1.5.tgz"
  sha256 "1b5eb887fbbff8488d3f19f0b8a5954265a6ad20515d064eda5c18ee9701d66f"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256                               arm64_sequoia: "b11d8fca9ed79ec30882e4f816e42525d4652f8741aef03e7e1b09bae0cf8a57"
    sha256                               arm64_sonoma:  "f295b06e219a2d41888a87f58f0d98e48e2f7de16eeaa3c878c431ea8a94d279"
    sha256                               ventura:       "86382fb5157f546d06a397607055cb744939930ffc686649f57cff608d6c3830"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "dc13bcca752fc16f33005b095e011acc146df74f8a239dc9c3513176b86e1785"
  end

  depends_on "node@24" # node-pty only works with the Node.js version that it was built for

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
    prepare_package_json
    ENV.prepend_path "PATH", formula_opt_bin("node@24")
    ENV.prepend_path "PATH", formula_opt_libexec("node@24")/"bin"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node@24")
    system "npm", "install", "--offline", *std_npm_args(ignore_scripts: false)
    (bin/"dg").write_env_script libexec/"bin/dg", PATH: "#{formula_opt_bin("node@24")}:$PATH"
  end

  test do
    assert_match "❌ No config found", shell_output("#{bin}/dg list")
    system formula_opt_bin("node@24")/"node", "-e", <<~JS
      require("node:module").createRequire("#{libexec}/lib/node_modules/@deepguide-ai/dg/package.json")("node-pty");
    JS
  end
end
