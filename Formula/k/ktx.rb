class Ktx < Formula
  desc "Executable context layer for data and analytics agents"
  homepage "https://github.com/Kaelio/ktx"
  url "https://registry.npmjs.org/@kaelio/ktx/-/ktx-0.19.1.tgz"
  sha256 "30389dd4f6cca9796755a77536709cf862599dd093a80cbc79bbc9c2a558ea5c"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "041312ae221de0aa56435b58c07d969dbf92312f44694b8f97b758030bc19939"
    sha256               arm64_tahoe:   "c907488b261e259ebb0bbf97c08c9a924566aabbae042a3853f35187169787ef"
    sha256               arm64_sequoia: "c907488b261e259ebb0bbf97c08c9a924566aabbae042a3853f35187169787ef"
    sha256 cellar: :any, arm64_linux:   "d577918f38e9c2a67fe09904fc681dd54bc78bdd8d4750adba82fe25c0272824"
    sha256 cellar: :any, x86_64_linux:  "4f1705f7afdd598b38c625bf7ae15c092a272d6d959712b5fceb43aa8af3aae2"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args

    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native = OS.linux? ? "#{os}-#{arch}-gnu" : "#{os}-#{arch}"
    node_modules = libexec/"lib/node_modules/@kaelio/ktx/node_modules"
    minicore_dir = node_modules/"snowflake-sdk/dist/lib/minicore/binaries"
    minicore_dir.each_child { |binary| rm binary unless binary.basename.to_s.include?(native) }
    # better-sqlite3 ships builds for every platform, including musl, and loads the one named like this.
    (node_modules/"better-sqlite3/prebuilds").each_child do |binary|
      rm binary if binary.basename.to_s != "#{os}-#{arch}.node"
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ktx --version")

    output = shell_output("#{bin}/ktx not-a-real-command 2>&1", 1)
    assert_match "unknown command 'not-a-real-command'", output

    sqlite = libexec/"lib/node_modules/@kaelio/ktx/node_modules/better-sqlite3"
    script = "console.log(new (require('#{sqlite}'))(':memory:').prepare('select 6 * 7 as n').get().n)"
    assert_equal "42", shell_output("#{formula_opt_bin("node")}/node -e \"#{script}\"").strip
  end
end
