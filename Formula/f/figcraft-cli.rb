class FigcraftCli < Formula
  desc "Headless FigCraft design tool to inspect, export and script files, with MCP"
  homepage "https://getartcraft.com/apps/figcraft"
  url "https://github.com/storytold/figcraft/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "c1e8f78dfdff6b1f695a89073b0d11fb85a690f896d38f9bb558e1514a457f3e"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/figcraft.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7a6e2170ccd992bbd0e1d62830d861859666a2517935c02eb06c6daa55117fdd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d9da238f90035c0b9f68b3d481882ee422d824b5c28e00a9111e661da7caa0ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a8a58f54131cd173994522cb99d18a23368d41873b0841159cbb12197eb6718d"
    sha256 cellar: :any,                 arm64_linux:   "26f343c370d8029966bd2180472170ff316d22727c0df2f0d2864b7ce95540cd"
    sha256 cellar: :any,                 x86_64_linux:  "157ac6065ae932bd552b1cccee9f897a603f3ffbca9bdf1f311a414a0394e174"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/figcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/figcraft-cli --version")

    (testpath/"script.jsonl").write <<~JSONL
      {"command":"frame.create","params":{"x":0,"y":0,"width":100,"height":50,"name":"A","props":{"fill":"#ff0000"}}}
      {"command":"frame.create","params":{"x":200,"y":0,"width":30,"height":30,"name":"B"}}
    JSONL
    output = shell_output("#{bin}/figcraft-cli run script.jsonl --out doc.figcraft --no-system-fonts")
    assert_equal [true, true], output.lines.map { |line| JSON.parse(line)["ok"] }

    info = JSON.parse(shell_output("#{bin}/figcraft-cli info doc.figcraft --json --no-system-fonts"))
    frames = info["pages"].first["frames"]
    assert_equal %w[A B], frames.map { |frame| frame["name"] }.sort

    system bin/"figcraft-cli", "export", "doc.figcraft", "-o", "out", "--no-system-fonts"
    png = (testpath/"out/A.png").binread
    assert_equal "\x89PNG".b, png[0, 4]
    assert_equal [100, 50], png[16, 8].unpack("NN")
  end
end
