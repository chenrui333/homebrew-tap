class EffectcraftCli < Formula
  desc "Headless EffectCraft motion graphics renderer and scripting tool, with MCP"
  homepage "https://getartcraft.com/apps/effectcraft"
  url "https://github.com/storytold/effectcraft/archive/refs/tags/v0.26.0-nightly.20261130.46338349682.1.g3e98b2377c86.tar.gz"
  version "0.26.0-nightly.20261130.46338349682.1.g3e98b2377c86"
  sha256 "84bffc2438b6c4d2a47fd2e1ed2c3a3f9b57c74a2ca77b687022b8308ee72616"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/effectcraft.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "56605500e3ba8cca69bcb5d02e2489f2e74f990e29bfa03effb157d330a3fab3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bfe72cdf2fef8bdc22cdd14a549143ea87a73c982259034ad09368805b3991b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "85a5bf63d789a4139463d6608c938d05d8ae02ff512bf69227120ab63bc83436"
    sha256 cellar: :any,                 arm64_linux:   "0b6668f0743444dd6c183eedf05d43fefa15041eb56520a53c467e5003ca19f0"
    sha256 cellar: :any,                 x86_64_linux:  "ff19e15c0025f0b1db9c586c97b45628c6d98614c54ac40e4ea78cbd3c3b1802"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/effectcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/effectcraft-cli --version")

    params = '{"name":"Main","width":320,"height":180,"duration":3}'
    output = shell_output("#{bin}/effectcraft-cli exec comp.new --params '#{params}' " \
                          "--empty --save-as test.ecproj --json")
    assert_equal "test.ecproj", JSON.parse(output)["saved"]

    solid = '{"color":"#00ff00","name":"Green"}'
    system bin/"effectcraft-cli", "exec", "layer.newSolid", solid, "test.ecproj", "--save", "--json"
    system bin/"effectcraft-cli", "set", "Main", "Green", "transform/opacity", "25", "test.ecproj", "--save", "--json"
    output = shell_output("#{bin}/effectcraft-cli get Main Green transform/opacity test.ecproj --json")
    assert_in_delta 25.0, JSON.parse(output)["value"], 0.001

    output = shell_output("#{bin}/effectcraft-cli render-frame test.ecproj --comp Main --out frame.png --json")
    frame = JSON.parse(output)
    assert_equal [320, 180], [frame["width"], frame["height"]]
    assert_equal "\x89PNG".b, (testpath/"frame.png").binread(4)
  end
end
