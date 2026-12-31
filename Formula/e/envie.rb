class Envie < Formula
  desc "Manage secrets and environment variables without local .env files"
  homepage "https://github.com/ilmari-h/envie"
  url "https://registry.npmjs.org/@envie/cli/-/cli-0.1.4.tgz"
  sha256 "671b653e4b6ab0e06e2364ab3934ef99d1d00c37ede06e1a10803ee2c5a3370c"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, all: "1c6f2ab42840737a865e74cf8c5fd72a0b490ae9c4c9b15fb61c68414d59f1a3"
  end

  depends_on "node"

  deny_network_access!

  def prepare_package_json
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.delete("devDependencies")
    (buildpath/"package.json").atomic_write(JSON.pretty_generate(package_json))
  end

  def fetch
    prepare_package_json
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    prepare_package_json
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    app_data = if OS.mac?
      Pathname(Dir.home)/"Library/Application Support/envie"
    else
      Pathname(Dir.home)/".local/share/envie"
    end
    app_data.mkpath
    (app_data/"last-version-check.txt").write Time.now.to_s

    assert_match "Error: No authentication token found.", shell_output("#{bin}/envie environment list 2>&1", 1)
    output = shell_output("#{bin}/envie login 2>&1", 1)
    assert_match "Login failed: Please specify which keypair to use", output
  end
end
