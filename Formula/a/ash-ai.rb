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
    sha256 cellar: :any,                 arm64_tahoe:   "814c41cc236aa4f2c52a30578c75ca18e833f85fd3829dca75e76f6193ac5270"
    sha256 cellar: :any,                 arm64_sequoia: "fad1f849e22bcf06d96d93477ddfe587c6a6ac000b21dc7c9de20c36ff734917"
    sha256 cellar: :any,                 arm64_sonoma:  "360afa513dbfdb0284883a547a0f05f2d6db223d499f922b7e9117341200fd74"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "08bf8358b6fb312d4020c599421fd845cc2ade4be6ba606632a5b522984467e3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "dc976ff9bfc43722b766a3fdb7bb8a65d05b618c876d7e36c11a1f26dd9694d9"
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
