class GlslAnalyzer < Formula
  desc "Language server for GLSL"
  homepage "https://github.com/nolanderc/glsl_analyzer"
  url "https://github.com/nolanderc/glsl_analyzer.git",
      tag:      "v1.7.1",
      revision: "d595fb18c165f9e6c0c99a39dd457b993cfdd9aa"
  license "GPL-3.0-only"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    manifest_sha256 "6a1680dfb0073bec06957314229a197f6f21815a933d4b883711afaad88606e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b596d3a7487a9b95160ea4f9cd66610a10729e035fc6c8eb3773a9f1b08833ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2b86234c89f190a530480e1b6f0a459f5c85f7d19866c67a3139b73569c76d5b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a7bd72d06910ee22b727a75c931ac2bc07415ade6b4c851b421462f1399e7768"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "71acf3e1bb6acb4a857d26bb9ccba49cde22467b66e8d13f464f8935f515eb52"
  end

  depends_on "zig@0.14" => :build

  deny_network_access!

  def install
    if OS.mac?
      # Use Zig's bundled Darwin libraries instead of incompatible SDK stubs.
      developer_dir = buildpath/"CommandLineTools"
      (developer_dir/"SDKs").mkpath
      (developer_dir/"usr").make_symlink "#{MacOS::CLT::PKG_PATH}/usr"
      ENV["DEVELOPER_DIR"] = developer_dir.to_s
      ENV["HOMEBREW_DEVELOPER_DIR"] = developer_dir.to_s
    end

    system "zig", "build", *std_zig_args(release_mode: :safe)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glsl_analyzer --version")

    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "rootUri": null,
          "capabilities": {}
        }
      }
    JSON

    input = "Content-Length: #{json.size}\r\n\r\n#{json}"
    output = pipe_output("#{bin}/glsl_analyzer", input, 0)
    assert_match(/^Content-Length: \d+/i, output)
  end
end
