class Dg < Formula
  desc "Self-testing CLI documentation tool that generates interactive demos"
  homepage "https://deepguide.ai/"
  url "https://registry.npmjs.org/@deepguide-ai/dg/-/dg-3.1.5.tgz"
  sha256 "1b5eb887fbbff8488d3f19f0b8a5954265a6ad20515d064eda5c18ee9701d66f"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "12acad02b9bcbe6dc7bc0be1ecd1ecd32bad444ca4398c929a378c6056a2f562"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "abc81b40cf3f50f3403233cdac7c357619609a0d9335fb370dc54ac07e07a419"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "025b51686275a31c61996d917fa39a98e78109a01b63e60896cea0e7b8f4a924"
    sha256 cellar: :any,                 arm64_linux:   "35e76694fe75e19a93dec075bdcddbed4f26af0882639728b0a3a4fff3f9b54c"
    sha256 cellar: :any,                 x86_64_linux:  "218f78ced106d4255792485d9cfc7480d5d0e490e99b95c7ec5b8c446147f52c"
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
