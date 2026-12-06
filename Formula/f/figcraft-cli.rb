class FigcraftCli < Formula
  desc "Headless FigCraft design tool to inspect, export and script files, with MCP"
  homepage "https://getartcraft.com/apps/figcraft"
  url "https://github.com/storytold/figcraft/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "2bb36bcc17080dc6a7bf6f1a252cdbcdb8a992960bd022157566f10d62d35585"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/figcraft.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "94eb8db3beec885c41ca3ff623f530eada0af8c625d9950d2e2f98cc69b79a09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f6773657aeacdd2965558b96b4dedae2b5fd2d15db58c6932b3072394975e37e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4e15d5d56fb6320eff3fedcb7b69879f57c2c08144caba40d739b97a661d2419"
    sha256 cellar: :any,                 arm64_linux:   "d25e6886efd6977568c8c81621443b014c325acfba27ddfb4feef0cb17bdb073"
    sha256 cellar: :any,                 x86_64_linux:  "e3de88c023c1c5a94fe261ace4c19d85e35cea9da7fc40e31d0ddcdaa3da43ba"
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
