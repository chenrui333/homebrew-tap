class RalphTui < Formula
  desc "AI agent loop orchestrator"
  homepage "https://ralph-tui.com"
  url "https://github.com/subsy/ralph-tui/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "2acc8812f65a6a5fdede1c46f73671435afbadddc83bce0a6b52ed0a0a11bd9a"
  license "MIT"
  revision 1
  head "https://github.com/subsy/ralph-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5d34ebee46c28894e66d23282ff65de63787e956a1be5849eb4636036e25897d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3bb6b1c88a2201eaf48344aa554573b8986362fd14ad4fb43ab0a8ec9d82f085"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "610ac10f98eac903029b79ae215d28dec20f4c688cff50339672e88701c24c11"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a5b2e4251e4c260ed64dd94fad0d404363ce2f97ea11f69a7e37d4912995edde"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1c1f87cc9d26857bd57d8e92dcf732c628d2c0bd7a9e1cfe2e199f8f040734d9"
  end

  depends_on "bun"

  deny_network_access!

  def fetch
    system formula_opt_bin("bun")/"bun", "install", "--frozen-lockfile", "--cache-dir", buildpath/"bun-cache"
  end

  def install
    bun = formula_opt_bin("bun")/"bun"
    platform = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    libopentui = shared_library("libopentui")
    opentui_dir = buildpath/"node_modules/@opentui/core-#{platform}-#{arch}"
    webgpu_dir = buildpath/"node_modules/bun-webgpu-#{platform}-#{arch}"
    notifier_dir = buildpath/"node_modules/node-notifier/vendor/mac.noindex"

    system bun, "run", "build"

    # Bun can hardlink this file to its cache; gzip only the private staging copy.
    cp opentui_dir/libopentui, opentui_dir/"#{libopentui}.raw"
    system "gzip", "-9", opentui_dir/"#{libopentui}.raw"
    mv opentui_dir/"#{libopentui}.raw.gz", opentui_dir/"#{libopentui}.gz"
    rm opentui_dir/libopentui
    rm opentui_dir/"index.ts"
    (opentui_dir/"index.ts").write <<~TS
      import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
      import { dirname, join } from "node:path";
      import { fileURLToPath } from "node:url";
      import { gunzipSync } from "node:zlib";

      const moduleDir = dirname(fileURLToPath(import.meta.url));
      const archivePath = join(moduleDir, "#{libopentui}.gz");
      const cacheRoot = process.env.XDG_CACHE_HOME || join(process.env.HOME || moduleDir, ".cache");
      const cacheDir = join(cacheRoot, "ralph-tui", "opentui");
      const dylibPath = join(cacheDir, "#{libopentui}");

      if (!existsSync(dylibPath)) {
        mkdirSync(cacheDir, { recursive: true });
        writeFileSync(dylibPath, gunzipSync(readFileSync(archivePath)));
      }

      export default dylibPath;
    TS
    rm_r webgpu_dir if webgpu_dir.exist?
    rm_r notifier_dir if notifier_dir.exist?

    libexec.install "dist", "node_modules", "package.json"

    rm bin/"ralph-tui" if (bin/"ralph-tui").exist?
    (bin/"ralph-tui").write <<~SHELL
      #!/bin/bash
      exec "#{bun}" "#{libexec}/dist/cli.js" "$@"
    SHELL
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ralph-tui --version")
    output = shell_output("#{bin}/ralph-tui status --json --cwd #{testpath} 2>&1", 2)
    assert_match "\"status\": \"no-session\"", output
  end
end
