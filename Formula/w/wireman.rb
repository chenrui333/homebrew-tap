class Wireman < Formula
  desc "TUI gRPC client"
  homepage "https://github.com/preiter93/wireman"
  url "https://github.com/preiter93/wireman/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "1b9f6b27c80d600bc0ad29e916e286d504bc0c5c2c56d89bf5f63db51ace1212"
  license "MIT"
  head "https://github.com/preiter93/wireman.git", branch: "main"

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
