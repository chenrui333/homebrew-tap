class Tapflow < Formula
  desc "Self-hosted iOS and Android simulator streaming for the whole team"
  homepage "https://github.com/jo-duchan/tapflow"
  url "https://registry.npmjs.org/tapflow/-/tapflow-0.38.1.tgz"
  sha256 "9b91afbd01b56eb429c20fdfbcf56890ca80236be76ec44ecf813c18f9eff4c8"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f9d33bc34d00efbaab6cb2242b09933a8ff1eabb85cad57a71f6918637b99835"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "bea035256c57b5a90f383b37bd3c8ebd1615564f347a5d00a580dccfdd53bf49"
  end

  depends_on :macos
  depends_on "node"

  on_macos do
    depends_on macos: :tahoe
  end

  preserve_rpath # Preserve the prebuilt nethook dylib ID without expanding its Mach-O header.

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args

    packages = libexec/"lib/node_modules/tapflow/node_modules/@tapflowio"
    dylib = packages/"ios-agent/bin/libtapflow-nethook.dylib"
    MachO::Tools.change_dylib_id(dylib, "@rpath/#{dylib.basename}")

    # better-sqlite3 ships builds for every platform and loads the one named like this.
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    (packages/"relay/dist/vendor/better-sqlite3/prebuilds").each_child do |binary|
      rm binary if binary.basename.to_s != "darwin-#{arch}.node"
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tapflow --version")

    output = shell_output("#{bin}/tapflow admin not-a-real-subcommand 2>&1", 1)
    assert_match "Unknown subcommand: admin not-a-real-subcommand", output

    # Open a database the way the relay server does.
    sqlite = libexec/"lib/node_modules/tapflow/node_modules/@tapflowio/relay/dist/lib/sqlite.js"
    query = "openDatabase('test.db').prepare('select 6 * 7 as n').get().n"
    script = "import('#{sqlite}').then((relay) => console.log(relay.#{query}))"
    assert_equal "42", shell_output("#{formula_opt_bin("node")}/node -e \"#{script}\"").strip
  end
end
