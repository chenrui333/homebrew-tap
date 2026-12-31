class CrossSeed < Formula
  desc "Fully-automatic cross-seeding with Torznab"
  homepage "https://www.cross-seed.org/"
  url "https://registry.npmjs.org/cross-seed/-/cross-seed-6.13.11.tgz"
  sha256 "46947ff387e76f19503b44999ba6d85414f2031808a13b3214e33514ee6dd20b"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f70ce8c17e85af17f86525ac47701c71cf0fd22ec1dba13f292d6370f1181181"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "960ae55787a9d06fb660ce82d2eaab6a1ad3d0159b8c47d801c4cfec00b61302"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "49c3e5b2648b54ef5fe5a8ed5dc66ac560cc3b20dd45e867d4dfc170029f51a0"
    sha256 cellar: :any,                 arm64_linux:   "136fb1832dce510b0459a84b87341acb38c03bc29693465ec2f8baea72a5fd77"
    sha256 cellar: :any,                 x86_64_linux:  "8903f4eeb49b3acf155e0abcd1a045555aab0d62dc4e1f53b94993c1f07d9be1"
  end

  depends_on "node@24"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    ENV.prepend_path "PATH", formula_opt_bin("node@24")
    ENV.prepend_path "PATH", formula_opt_libexec("node@24")/"bin"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node@24")
    node_path = "#{formula_opt_bin("node@24")}:#{formula_opt_libexec("node@24")}/bin:$PATH"

    system "npm", "install", "--offline", *std_npm_args(ignore_scripts: false)
    (bin/"cross-seed").write_env_script libexec/"bin/cross-seed", PATH: node_path
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cross-seed --version")

    system bin/"cross-seed", "gen-config"
    assert_path_exists testpath/".cross-seed/cross-seed.db"
    assert_match "List of Torznab URLs", (testpath/".cross-seed/config.js").read
  end
end
