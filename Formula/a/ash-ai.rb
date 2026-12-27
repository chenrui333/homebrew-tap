class AshAi < Formula
  desc "Deploy and manage Ash AI agents"
  homepage "https://github.com/ash-ai-org/ash-ai"
  url "https://github.com/ash-ai-org/ash-ai/archive/refs/tags/%40ash-ai%2Fcli%400.0.25.tar.gz"
  sha256 "87460937f961d99e02ced34b363289a71592dbfa55300f9edf37ff1792be7f90"
  license "MIT"
  head "https://github.com/ash-ai-org/ash-ai.git", branch: "main"

  # The monorepo also tags its libraries, which have higher versions than the CLI.
  livecheck do
    url :stable
    regex(%r{^@ash-ai/cli@v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0bbd0d1354cd8538aa7a399f89b3cbf28fe987efdb1d9379a6b60e97110a09c0"
    sha256 cellar: :any, arm64_tahoe:   "83c0c463f81246741e761abd7c0c4d975742b426f215a1a1c125f29b8062c695"
    sha256 cellar: :any, arm64_sequoia: "8ce7e1921bb8a8bf43813a432e2c4c528e9b93d3e94d3a3eaa84de669b300d11"
    sha256 cellar: :any, arm64_linux:   "6f41881ceb1698e220feefb87cc741570627b79fd7d1688e2131e1d6056ad060"
    sha256 cellar: :any, x86_64_linux:  "d08f4d52a8440a56e145f64ec6726646a0116d8223d3343e1c0fd02874083212"
  end

  depends_on "pnpm@9" => :build
  depends_on "node@24"
  depends_on "pcre2"

  deny_network_access!

  def fetch
    ENV.prepend_path "PATH", formula_opt_bin("node@24")
    ENV.prepend_path "PATH", formula_opt_libexec("node@24")/"bin"

    system "pnpm", "install", "--frozen-lockfile"
    system "pnpm", "--filter", "@ash-ai/cli", "deploy", "--prod", buildpath/"pnpm-deploy"
    rm_r buildpath/"pnpm-deploy"
  end

  def install
    platform_arch = Hardware::CPU.arm? ? "arm64" : "x64"
    platform_os = OS.mac? ? "darwin" : "linux"
    node_bin = formula_opt_bin("node@24")
    node_libexec_bin = formula_opt_libexec("node@24")/"bin"
    node_path = "#{node_bin}:#{node_libexec_bin}:$PATH"

    ENV.prepend_path "PATH", node_bin
    ENV.prepend_path "PATH", node_libexec_bin

    system "pnpm", "--offline", "--filter", "@ash-ai/shared", "build"
    system "pnpm", "--offline", "--filter", "@ash-ai/cli", "build"
    system "pnpm", "--offline", "--filter", "@ash-ai/cli", "deploy", "--prod", libexec

    ripgrep_vendor = libexec/"node_modules/@anthropic-ai/claude-agent-sdk/vendor/ripgrep"
    if ripgrep_vendor.directory?
      ripgrep_platform = "#{platform_arch}-#{platform_os}"
      ripgrep_vendor.children.each do |path|
        next if [ripgrep_platform, "COPYING"].include?(path.basename.to_s)

        rm_r path
      end
    end

    sharp_platform = "#{platform_os}-#{platform_arch}"
    sharp_vendor = libexec/"node_modules/.pnpm"
    if sharp_vendor.directory?
      sharp_vendor.children.each do |path|
        basename = path.basename.to_s
        next unless basename.start_with?("@img+sharp-")
        next if basename.include?(sharp_platform)

        rm_r path
      end
    end

    chmod 0755, libexec/"dist/index.js"
    (bin/"ash").write_env_script libexec/"dist/index.js", PATH: node_path
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ash --version")
    assert_match "Container:", shell_output("#{bin}/ash status")
  end
end
