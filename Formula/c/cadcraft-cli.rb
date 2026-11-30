class CadcraftCli < Formula
  desc "Headless CADCraft 2D CAD tool to inspect, convert and script DXF, with MCP"
  homepage "https://getartcraft.com/apps/cadcraft"
  url "https://github.com/storytold/cadcraft/archive/refs/tags/v0.21.0-nightly.20261130.46331275667.1.gcb12bc798478.tar.gz"
  version "0.21.0-nightly.20261130.46331275667.1.gcb12bc798478"
  sha256 "6e088f54beae05d617fd6a961cf8d8b79c8eb5a59ecf47233ab409061824260f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/cadcraft.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8bc2569556a747eeee075a927d9801e254ba92744817569961bc79ffee44c4e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6999fc476e7e7d24f4b249934d3564be5d42f4f4bd4df3d7e42df2909532053b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ec34b995237cfc85baf46d0833348236235ff6cc53f7088279131fa7ec4af6a7"
    sha256 cellar: :any,                 arm64_linux:   "547dfc4125fdce513683d28e32cdeff87e7b3b784f5ed5aa561f9311f1899efa"
    sha256 cellar: :any,                 x86_64_linux:  "2a13b80133ca391a28d2a13f412069ffa026fd2b68f2048383b5859803d59c8b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/cadcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cadcraft-cli --version")

    system bin/"cadcraft-cli", "run", "--metric",
           "--cmd", 'ellipse {"center":[0,0],"major":[10,0],"ratio":0.5}',
           "--save", "test.dxf"
    assert_match "ELLIPSE", (testpath/"test.dxf").read

    info = JSON.parse(shell_output("#{bin}/cadcraft-cli info test.dxf"))
    assert_equal 1, info["entityCount"]

    system bin/"cadcraft-cli", "convert", "test.dxf", "test.png"
    assert_equal "\x89PNG".b, (testpath/"test.png").binread(4)
  end
end
