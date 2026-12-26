class Rail < Formula
  desc "Terminal mail client for Gmail and Microsoft 365"
  homepage "https://github.com/vitosans/rail"
  url "https://github.com/vitosans/rail/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "9b334987a4e120e550838dc575210cf653d06455c70119df2eebeee4310153d7"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vitosans/rail.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "737f5918192722ddba6f2b884b8c171d60af7e728b0e82b1c46a2065d0c2c36a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9659e1e663b68768867cfb02e401204a7c54f8775ddf798551d1aa3aef6f0fa6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "70a3852273aa0a3e4e1167cd83d6f9ce274c14fab87d5b3e5de7843f320b87a8"
    sha256 cellar: :any,                 arm64_linux:   "d16b253caa04c94009cebb84e7ecb88a3a9c360f1249af08972b4690f636a138"
    sha256 cellar: :any,                 x86_64_linux:  "216834b2a1f58ae41a6a7701f157d98df5e3bbc713495701eee33e1f7fafde7b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/rail")
  end

  service do
    run [opt_bin/"rail", "daemon", "run"]
    keep_alive successful_exit: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rail --version")

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"brew","version":"1.0"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
    JSON
    assert_match(/"serverInfo":\{"name":"rail","version":"#{Regexp.escape(version.to_s)}"/,
                 pipe_output("#{bin}/rail mcp", json, 0))
  end
end
