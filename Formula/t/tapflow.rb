class Tapflow < Formula
  desc "Self-hosted iOS and Android simulator streaming for the whole team"
  homepage "https://github.com/jo-duchan/tapflow"
  url "https://registry.npmjs.org/tapflow/-/tapflow-0.39.1.tgz"
  sha256 "a8364a262aa02f5bc50d111b6dbe38b74fa57a1a158f4128a034beb7a7d04fd7"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b4230a6a83701af4f42239ab86dfdf7028b30f88f64d36413b9e8ced566ea4b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "baf3cf90cb49a104a3d9469ab5411c652a13cf892484c3f53e2e47744bc643a7"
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
