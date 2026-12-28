class Hapi < Formula
  desc "Agentic coding - access coding agent anywhere"
  homepage "https://github.com/tiann/hapi"
  url "https://github.com/tiann/hapi/archive/refs/tags/v0.37.5.tar.gz"
  sha256 "a7587061c0c3a55e9669b1f22e17489f42d171265460ecbb91713b971eb235f4"
  license "AGPL-3.0-only"

  # Upstream also has tags such as `pr-attach-proof-1990`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0db3053783ea316478a269ac87b59ac23968ef9772382e7a9495eb3dd609190d"
    sha256 arm64_tahoe:   "26580ff9750bf2d3f242ec8833025fd77b7cbfd4af0ffeb5cad0c98706edf903"
    sha256 arm64_sequoia: "e82ce5472ceff116ed880aada216349033eb34e8fb6756147c3cdb55caaa47ee"
    sha256 arm64_linux:   "4005874cfed564e5abe6057ee999c3eed488af081f1e43706cd8a053e57aafe9"
    sha256 x86_64_linux:  "3a2be5be779d069ae4c6df674b43393f07ce51b29d86d7c4ec95142666125950"
  end

  depends_on "bun" => :build
  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "difftastic"
  depends_on "ripgrep"

  on_linux do
    depends_on "icu4c@79"
  end

  resource "tunwg" do
    url "https://github.com/tiann/tunwg/archive/refs/tags/v26.08.03+122a6d0.tar.gz"
    sha256 "a724a5c3d2f88b40fbe42d09090266cdc8551a55ccb0cf19e450f63613cc8393"
  end

  deny_network_access!

  def fetch
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts",
           "--cache-dir", buildpath/"bun-cache"
    resource("tunwg").stage do
      system "go", "mod", "download"
    end
  end

  def install
    if OS.linux?
      bun_icu = Formula["bun"].deps.find { |dep| dep.name.start_with?("icu4c") }.to_formula
      odie "Update icu4c dependency!" if bun_icu.name != "icu4c@79"
    end

    # Homebrew retains the workspace and node_modules populated by fetch.
    resource("tunwg").stage do
      system "go", "build", *std_go_args(output: libexec/"tunwg", ldflags: "-s -w"), "./tunwg"
    end

    # Use brewed helpers instead of embedding upstream's prebuilt archives.
    { "ripgrep" => "rg", "difftastic" => "difft" }.each do |tool, executable|
      inreplace "cli/src/modules/#{tool}/index.ts", /function getBinaryPath\(\): string \{.*?^\}/m,
                "function getBinaryPath(): string { return '#{formula_opt_bin(tool)}/#{executable}'; }"
    end
    %w[cli/src/runtime/assets.ts hub/src/tunnel/tunnelManager.ts].each do |path|
      inreplace path, /function getTunwgPath\(\): string \{.*?^\}/m,
                "function getTunwgPath(): string { return '#{opt_libexec}/tunwg'; }"
    end
    inreplace "cli/src/runtime/assets.ts",
              /export async function ensureRuntimeAssets\(\): Promise<void> \{.*?^\}/m,
              "export async function ensureRuntimeAssets(): Promise<void> {}"

    system "bun", "run", "build:web"
    cd "hub" do
      system "bun", "run", "generate:embedded-web-assets"
    end
    cd "cli" do
      system "bun", "build", "src/bootstrap.ts", "--compile", "--no-compile-autoload-dotenv",
             "--no-compile-autoload-bunfig", "--outfile", bin/"hapi"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hapi --version")
    assert_match "specify one of port to forward", shell_output("#{libexec}/tunwg 2>&1", 1)
  end
end
