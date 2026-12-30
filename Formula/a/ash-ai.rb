class AshAi < Formula
  desc "Deploy and manage Ash AI agents"
  homepage "https://github.com/ash-ai-org/ash-ai"
  url "https://github.com/ash-ai-org/ash-ai/archive/refs/tags/%40ash-ai%2Fcli%400.0.25.tar.gz"
  sha256 "87460937f961d99e02ced34b363289a71592dbfa55300f9edf37ff1792be7f90"
  license "MIT"
  revision 1
  head "https://github.com/ash-ai-org/ash-ai.git", branch: "main"

  # The monorepo also tags its libraries, which have higher versions than the CLI.
  livecheck do
    url :stable
    regex(%r{^@ash-ai/cli@v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7505a1a74ec02f3547ff70092db8f139aa79ab97aa1367c88bfbd1d0541e95b9"
    sha256 cellar: :any, arm64_tahoe:   "a10d17bebd1fab58515bd6945ecebe0fb50471b2b62ac0bbb90b89a9b32be32a"
    sha256 cellar: :any, arm64_sequoia: "b8d3a4de281a89c7f0175e91e22ab2ae9b440a058bc5c81d3d89a5e0b6dc791b"
    sha256 cellar: :any, arm64_linux:   "6694edb06ca76d11008bbe7f46e698e117e0fc3aa8bc76810ee7170fd4f616c9"
    sha256 cellar: :any, x86_64_linux:  "b1f85b8c9f3cb4a4893eb6c7ee465585ac3a7b2552441d68fb757949e26d0942"
  end

  depends_on "pnpm@9" => :build
  depends_on "node@24"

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

    # `pnpm deploy` also installs the proprietary Claude Agent SDK of other packages; the CLI does not use it.
    rm libexec/"node_modules/@anthropic-ai/claude-agent-sdk"
    rm_r libexec.glob("node_modules/.pnpm/@anthropic-ai+claude-agent-sdk@*")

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
    assert_empty libexec.glob("node_modules/**/*claude-agent-sdk*", File::FNM_DOTMATCH)
  end
end
