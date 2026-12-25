class Rail < Formula
  desc "Terminal mail client for Gmail and Microsoft 365"
  homepage "https://github.com/vitosans/rail"
  url "https://github.com/vitosans/rail/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "9b334987a4e120e550838dc575210cf653d06455c70119df2eebeee4310153d7"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vitosans/rail.git", branch: "main"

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
