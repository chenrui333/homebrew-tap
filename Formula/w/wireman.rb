class Wireman < Formula
  desc "TUI gRPC client"
  homepage "https://github.com/preiter93/wireman"
  url "https://github.com/preiter93/wireman/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "1b9f6b27c80d600bc0ad29e916e286d504bc0c5c2c56d89bf5f63db51ace1212"
  license "MIT"
  head "https://github.com/preiter93/wireman.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "37c213afa035e17ea36f2632f3c964bea19d9fbb1be66b4de16e892292ec6e52"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b9ea307a768f3fb85b9c86cbc8ce8bde855890a30f69ea361a957879b8832c81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4bd20f326fd7253ab60ecd277fd53eeff781f77e4505981d1733c225d23e5224"
    sha256 cellar: :any,                 arm64_linux:   "1723e67059290fb22ffe9e4e227a0fb95ae3e097b9b9f17aa48b4ac2fa8fed94"
    sha256 cellar: :any,                 x86_64_linux:  "9aad51ca153fa39c7b6f38c405c332a6570b22fcaa277465a952eaf956eaf14d"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "wireman")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wireman --version")

    (testpath/"greeter.proto").write <<~PROTO
      syntax = "proto3";
      package demo;

      service Greeter {
        rpc SayHello (HelloRequest) returns (HelloReply);
      }

      message HelloRequest {
        string name = 1;
      }

      message HelloReply {
        string message = 1;
      }
    PROTO
    (testpath/"wireman.toml").write <<~TOML
      includes = ["#{testpath}"]
      files = ["greeter.proto"]
    TOML

    call = "#{bin}/wireman --config wireman.toml call --address http://127.0.0.1:1"
    output = shell_output("#{call} demo.Greeter.Missing 2>&1", 1)
    assert_match "method demo.Greeter.Missing not found", output
    output = shell_output("#{call} --data '{\"nickname\":\"brew\"}' demo.Greeter.SayHello 2>&1", 1)
    assert_match "unrecognized field name 'nickname'", output
  end
end
