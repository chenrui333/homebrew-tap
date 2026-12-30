class Ttymap < Formula
  desc "Scriptable terminal map viewer with 3D rendering"
  homepage "https://kohei-wada.github.io/ttymap/"
  url "https://github.com/Kohei-Wada/ttymap/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "048b30f3d6d1737b434f4143ee63667651ba686d9c15110fd542325c6db91cee"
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
    manifest_sha256 "f4d9747b821e806170e75d2cea67edb4b312603c33eba4363e71f0f6d1e4a1f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "78c971249a512555cba082e4b57fa4a7f6645c383806ba9a6f5f9fab0582076f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "14113272b072567a6a9232dc0e6ecc1f7eaabc5eaf2e6bd7dc4ce2fee6f2da2a"
    sha256 cellar: :any,                 arm64_linux:   "0f64e844b6ee11d156098fe18654a4ee368ee00a0831f33aa1e21df0588c4883"
    sha256 cellar: :any,                 x86_64_linux:  "65d9b84c976504e65c5c9facb7f6ee1cbf16753420ffd29faf93cd0b48aefde3"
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
