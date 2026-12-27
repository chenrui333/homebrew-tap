class Curlconverter < Formula
  desc "Transpile curl commands into Python, JavaScript and 27 other languages"
  homepage "https://curlconverter.com/"
  url "https://registry.npmjs.org/curlconverter/-/curlconverter-5.0.0.tgz"
  sha256 "861e38d9d71c08b6f1f27f3f68ed7b6c5d426ba0b90217b83500cbb88a75c46b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d6fb452bca7ad54ea237f39efbbc41fe16a16b409577df0ed84fe65b8ceaec57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2bfa91254eda149ee3b32c1e15d47ec4dc5077e9541dbdde911b1462d419809f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8d6d8d828a6b439bdd4eb8cf64b5a441bafa7ce6db80d92adc377aee60866d65"
    sha256 cellar: :any,                 arm64_linux:   "835d88704e78b0f887dc572783f1bc077da02c530086e6d910c917ef9949f0b3"
    sha256 cellar: :any,                 x86_64_linux:  "ac98bab234ab072447356493a3053dc4d65c0b395eb741da28680b0d94f4cd78"
  end

  depends_on "python@3.14" => :build
  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/curlconverter/node_modules"
    inreplace node_modules/"tree-sitter/binding.gyp", "c++17", "c++20"
    %w[tree-sitter tree-sitter-bash].each do |name|
      cd node_modules/name do
        rm_r "prebuilds"
        system "node", formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js",
               "rebuild", "--nodedir=#{formula_opt_prefix("node")}",
               "--python=#{formula_opt_bin("python@3.14")}/python3.14"
      end
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/curlconverter --version")
    output = shell_output("#{bin}/curlconverter --language python https://example.com")
    assert_match "response = requests.get('https://example.com')", output
  end
end
