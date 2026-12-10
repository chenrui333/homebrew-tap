class Ktx < Formula
  desc "Executable context layer for data and analytics agents"
  homepage "https://github.com/Kaelio/ktx"
  url "https://registry.npmjs.org/@kaelio/ktx/-/ktx-0.17.1.tgz"
  sha256 "c4a995937ee556584d04fee47b4bf1883987586c70492f8f1c75df18e547720f"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0bf0c09659afd98a3af0d12f455cf6dfcc719dc2658a052cecc7e035f8bb4835"
    sha256               arm64_tahoe:   "a74433bff325a36aa7e36e3044873f8d94853a72da0d306df89bb3d781cd5291"
    sha256               arm64_sequoia: "d3e7b1c9b116c26db4e261d111451dd0ecfa5875be40e5506f5421b837fb8e0f"
    sha256 cellar: :any, arm64_linux:   "406e676ee9ba5ec3c409ea5d25608a40b1cef9ae6ff76e94081b6d8f2605ec35"
    sha256 cellar: :any, x86_64_linux:  "f21d8b730e57384344b35c3610f5b00c55f41264a470e9f313db79db0db328ce"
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
    minicore_dir = libexec/"lib/node_modules/@kaelio/ktx/node_modules/snowflake-sdk/dist/lib/minicore/binaries"
    minicore_dir.each_child { |binary| rm binary unless binary.basename.to_s.include?(native) }

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ktx --version")

    output = shell_output("#{bin}/ktx not-a-real-command 2>&1", 1)
    assert_match "unknown command 'not-a-real-command'", output
  end
end
