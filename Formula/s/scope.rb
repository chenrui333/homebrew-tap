class Scope < Formula
  desc "Serial monitor with scripting support"
  homepage "https://github.com/matheuswhite/scope-rs"
  url "https://github.com/matheuswhite/scope-rs/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "96e67597f2fe1fd130ab03a6c04927ca01f038702d5f2a971d1c63f6b2e75029"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/matheuswhite/scope-rs.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1ca2fd75257954d5f72ca372ce533316646807eddc3c1f6c9bdd757770fa8aba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "20c701dbf6704f427779933dc5269c47a94f767d634b3219ecb106be861af7a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "30e7d30c3cfeb4d4c0cad3119fb15836a68a6cef3631b8253d6f5415f7d0b500"
    sha256 cellar: :any,                 arm64_linux:   "5f741339cddfa6e10ee2ab969f9e4745ae1d3e6364af91bd5af9d3b81dab1d09"
    sha256 cellar: :any,                 x86_64_linux:  "33dfd26f7895dafe9b88edd0b6dba05f6cdddb603ba13d8995c2dc10f07a785c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "systemd"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"scope", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/scope --version")
    output = shell_output("#{bin}/scope --name '' list 2>&1", 1)
    assert_match "session name cannot be empty", output
  end
end
