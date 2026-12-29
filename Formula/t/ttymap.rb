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
    manifest_sha256 "caa2a37180056256178da42fa68440adbf250479b44a12d3ba9ef60a344a792d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "06be04ef8939afef9eb59f8a6b3deda23ace08567c3c43dfaea78dcfdc066b6d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cbf430fc26e9d88dd29c3f415873972a6ccc647734e4249d69ebd05daed7c8a8"
    sha256 cellar: :any,                 arm64_linux:   "c1bae4edd28874b285512be577699ef9a416254c01f3b920ff33d0787ac8b143"
    sha256 cellar: :any,                 x86_64_linux:  "66333235f8fd29120f34df2abb2ac8b3a773b0e9ddd51bbb216b36858844d81c"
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
