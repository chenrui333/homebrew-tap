class Tabminal < Formula
  desc "Cloud-Native, Proactive AI Integrated Terminal works in modern browsers"
  homepage "https://github.com/Leask/Tabminal"
  url "https://registry.npmjs.org/tabminal/-/tabminal-3.0.43.tgz"
  sha256 "00757fdcd41c157de6397064fbab0320b88b8d62e5e8f234dbd1d2d67e386b67"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "da0d779e9d208ad30731229e6bc164404b3b57ee3ca0022b544dabea71a54bed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f903b4d26df3a16d502a62e564cc2dcd91a2f40879a99f1b9afcc79f3c2f7062"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f903b4d26df3a16d502a62e564cc2dcd91a2f40879a99f1b9afcc79f3c2f7062"
    sha256 cellar: :any,                 arm64_linux:   "42550b246ec8444df23444f535db1ade24523fb25eee4bec4ecc787a298a278d"
    sha256 cellar: :any,                 x86_64_linux:  "1bd8fc4861c629997ae86e7779f12c45d4be6ca5c4f06dcf114156ede8cbbd9c"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    if OS.linux?
      ENV["npm_config_build_from_source"] = "true"
      # Build node-pty against Homebrew's Node headers instead of downloading them.
      ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    end
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args

    prebuilds = libexec/"lib/node_modules/tabminal/node_modules/node-pty/prebuilds"
    if OS.linux?
      cd libexec/"lib/node_modules/tabminal" do
        system "npm", "rebuild", "node-pty", "--build-from-source"
      end
      rm_r prebuilds if prebuilds.exist?
    elsif OS.mac? && Hardware::CPU.arm?
      rm_r prebuilds/"darwin-x64" if (prebuilds/"darwin-x64").exist?
    elsif OS.mac? && Hardware::CPU.intel?
      rm_r prebuilds/"darwin-arm64" if (prebuilds/"darwin-arm64").exist?
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "\"version\": \"#{version}\"", (libexec/"lib/node_modules/tabminal/package.json").read

    require "open3"

    output, status = Open3.capture2e(bin/"tabminal", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "No password provided", output
  end
end
