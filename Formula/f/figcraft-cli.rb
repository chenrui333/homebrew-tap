class FigcraftCli < Formula
  desc "Headless FigCraft design tool to inspect, export and script files, with MCP"
  homepage "https://getartcraft.com/apps/figcraft"
  url "https://github.com/storytold/figcraft/archive/refs/tags/v0.18.1-nightly.20261128.46175678174.1.gda542e24d01d.tar.gz"
  version "0.18.1-nightly.20261128.46175678174.1.gda542e24d01d"
  sha256 "6ab5bfabf94b30046b0be940e138bb1fa243dd8d205386c634de8c15cbb6cb91"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/figcraft.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "652d04ec3021b45cf12c66274096e1ed4c149588c797e86d9a19b118515d3b83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6b733e970aef2e3652b822e34abbbdf759b862e4c3b209e262ef86737f6c0006"
    sha256 cellar: :any,                 arm64_linux:   "1392596f391ca83a55932bf986519964c4de7a2518bf0128df0c80dd7b9f37d8"
    sha256 cellar: :any,                 x86_64_linux:  "83ab32334e38b76c5a237ab78320bdf3dfd16db959fc2a130006f9f50169ca7f"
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
