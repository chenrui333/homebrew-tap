class Ktx < Formula
  desc "Executable context layer for data and analytics agents"
  homepage "https://github.com/Kaelio/ktx"
  url "https://registry.npmjs.org/@kaelio/ktx/-/ktx-0.17.0.tgz"
  sha256 "508e6f2aa9312767f1e5c029b776cb18031c1a742aa656a611a0b8696d5982b0"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "87573f57cdca898b231347fe4a08254fd10538d3a028d7d1c9302eb3b94f19ed"
    sha256               arm64_tahoe:   "fe3a38dae206d039296ec348e68e81ac00e2aaaf1f51614b8d4c2b14974ecda8"
    sha256               arm64_sequoia: "3b3202d95f24433601ce5408736854f394e244ee5468e0c2d28b855c95b3b3af"
    sha256 cellar: :any, arm64_linux:   "7541237e344425717bbce312259d25c1fd35e27466b6bb97aad0269193676cd3"
    sha256 cellar: :any, x86_64_linux:  "4b06a50129998ba2299b132f76a03dc0daeed0b7f8beec79e57cf488dc7d3365"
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
