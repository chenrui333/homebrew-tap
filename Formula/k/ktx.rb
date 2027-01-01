class Ktx < Formula
  desc "Executable context layer for data and analytics agents"
  homepage "https://github.com/Kaelio/ktx"
  url "https://registry.npmjs.org/@kaelio/ktx/-/ktx-0.19.1.tgz"
  sha256 "30389dd4f6cca9796755a77536709cf862599dd093a80cbc79bbc9c2a558ea5c"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ff309801f9d2e0d7cf48cdba21de97965a96dee510e50c4d2c2e3f34ffcd4f1c"
    sha256               arm64_tahoe:   "8592dbef387e44de070a9664466dafe27b002ab39128fd49acd4d173b3c2b223"
    sha256               arm64_sequoia: "8592dbef387e44de070a9664466dafe27b002ab39128fd49acd4d173b3c2b223"
    sha256 cellar: :any, arm64_linux:   "c5b275df3267a05cd1b11cf9a3ee484c03738a6fab9ae55fda6fe407430359bc"
    sha256 cellar: :any, x86_64_linux:  "83e2162d341f129051384912aea959745cf1b9cfe534b2d15e818a81acab5fbc"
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
