class RalphTui < Formula
  desc "AI agent loop orchestrator"
  homepage "https://ralph-tui.com"
  url "https://github.com/subsy/ralph-tui/archive/refs/tags/v0.12.2.tar.gz"
  sha256 "53aabfd9dc56e449844ddcfe24445973b0e0e7ac0f618b6c6175306decf88aa9"
  license "MIT"
  head "https://github.com/subsy/ralph-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "87e96609c242f373b4b7ac1b537cff2c1a4423e72eea4ce9a5a3bc0f3e0bd3a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7ee8b9acad496e05cb0d121927bbfd96b3d21e68346b155aa5442a55f3df3c3b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3e1a0ba803d59c230c9fb178f468a3c8dfc1a8ba39652f15ed71ce404c2a4877"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6cf644912cf66b3467b58dd7901777965cd16118860eac4dd229ccbad43091cc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "66086bd346d3e75270674354e38477625500a0aa0b03753b75fa5cd6c9654169"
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
