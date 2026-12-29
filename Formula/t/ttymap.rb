class Ttymap < Formula
  desc "Scriptable terminal map viewer with 3D rendering"
  homepage "https://kohei-wada.github.io/ttymap/"
  url "https://github.com/Kohei-Wada/ttymap/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "6e59ed8d37b5dcbc310efd1b1ba3ba5c85c1e94fa9fddc33dd27693644b2d8da"
  # The binary embeds the JetBrains Mono font and a table of bridges from OpenStreetMap.
  license all_of: [
    { any_of: ["MIT", "Apache-2.0"] },
    "ODbL-1.0",
    "OFL-1.1",
  ]
  head "https://github.com/Kohei-Wada/ttymap.git", branch: "main"

  # The repository also has tags for data sets.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "24d7432195f9a1eb53910192f761056d73958026dea7c873121e31624b918d43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8e130d26da02a7faad398f9b5cc4bd3ae23886f5dcbc23b5e6f4f7e47c2c7d06"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2bf38677125655d7aefc4a17f4cd58ed2ee97b01aecf195adbd568b6c1b3d5a2"
    sha256 cellar: :any,                 arm64_linux:   "49f4ecbcf6dc1d71dc958b9a57775878e6d1ebdcd6663be88b3e255c464d5edc"
    sha256 cellar: :any,                 x86_64_linux:  "4279dfa31915df939c5ee4d5a866c5a0e95bea311796cbcae4beeeb675684e8b"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Look for the bundled Lua runtime in Homebrew's prefix.
    inreplace "ttymap-lua/src/runtimepath.rs", "/usr/local/share/ttymap", opt_pkgshare
    system "cargo", "install", *std_cargo_args(path: "ttymap-app")
    pkgshare.install "runtime/lua", "runtime/init.lua"
    pkgshare.install "ttymap-app/assets/fonts/OFL.txt" => "JetBrainsMono-OFL.txt"
    pkgshare.install "ttymap-engine/data/bridges-LICENSE.txt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ttymap --version")
    refute_includes (bin/"ttymap").binread, "/ttymap-#{version}/ttymap-lua"

    # Run a plugin on a headless screen with the bundled Lua runtime.
    (testpath/"ttymap-pin/lua/plugin/pin.lua").write <<~LUA
      ttymap.register_palette_command({
          id = "pin", key = "P", label = "Pin the map center",
          invoke = function()
              local cam = ttymap.map.camera()
              ttymap.notify(("pinned %.4f, %.4f"):format(cam.lon, cam.lat))
          end,
      })
    LUA
    (testpath/"ttymap-pin/test/pin_spec.lua").write <<~LUA
      local t = require "ttymap.test"

      describe("pin", function()
          it("pins the map center", function()
              require "plugin.pin"
              ttymap.map.set_camera { lon = 139.7671, lat = 35.6812 }
              t.step()
              t.keys("P")
              assert(t.screen():find("pinned 139.7671, 35.6812", 1, true))
          end)
      end)
    LUA
    assert_match "1 passed, 0 failed", shell_output("#{bin}/ttymap test ttymap-pin")
  end
end
