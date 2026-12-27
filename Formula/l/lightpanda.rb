class Lightpanda < Formula
  desc "Headless browser designed for AI and automation"
  homepage "https://github.com/lightpanda-io/browser"
  url "https://github.com/lightpanda-io/browser/archive/refs/tags/1.0.11.tar.gz"
  sha256 "098e6eb0f8df07c4eefe4f65bd48b08a0c82f7bc3708170eb2cbd4f3dcd109a3"
  license "AGPL-3.0-or-later"
  revision 1
  head "https://github.com/lightpanda-io/browser.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c33f63552e8256a2486c1efb4213660d40496f496f0802e7eb12b1b916e487ad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d95e87d2ac6ae35223f5f12de213c80ee9090ee354f10d2a8414bedf7a07827d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "040176efb1302a429ab1f0e9a153e7fdf0212146888eaf271353598b9a3cb57b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "10c810bda25ec1be850c6ac1c74807478a2a45f308907f1d0cd07aa0eff64090"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ad9e0d136e866fa468f7a5992a040686d29614c6dbda0eb701bb32376bf0e19a"
  end

  depends_on "rust" => :build
  depends_on "zig" => :build

  # Upstream links this prebuilt V8. Keep it in sync with the `zig-v8` and `v8` versions in
  # .github/actions/install/action.yml of the release.
  on_macos do
    on_arm do
      resource "libc_v8" do
        url "https://github.com/lightpanda-io/zig-v8-fork/releases/download/v0.6.7/libc_v8_15.5.35.13_macos_aarch64.a"
        sha256 "f16c115a74c05dd0dced03d62bc2dfff6d380c4554fa165c136caa9566b22643"
      end
    end
    on_intel do
      resource "libc_v8" do
        url "https://github.com/lightpanda-io/zig-v8-fork/releases/download/v0.6.7/libc_v8_15.5.35.13_macos_x86_64.a"
        sha256 "e8df2662e4f089f41d86028d3e8e0fc8834111e5cb2a3b2860712fab29e3b1be"
      end
    end
  end

  on_linux do
    on_arm do
      resource "libc_v8" do
        url "https://github.com/lightpanda-io/zig-v8-fork/releases/download/v0.6.7/libc_v8_15.5.35.13_linux_aarch64.a"
        sha256 "fe6b68fc979474821a83ab4863d01624aef50b9c797d85e888067756d79fba90"
      end
    end
    on_intel do
      resource "libc_v8" do
        url "https://github.com/lightpanda-io/zig-v8-fork/releases/download/v0.6.7/libc_v8_15.5.35.13_linux_x86_64.a"
        sha256 "0a7f8df1a48d36dc5e2c24dcd5dc03c099f56114f689572efcb53f724eb480bc"
      end
    end
  end

  deny_network_access!

  def fetch
    cd("src/rust") { system "cargo", "fetch", *std_cargo_fetch_args }
    system "zig", "build", "--fetch=all"
  end

  def install
    v8 = resource("libc_v8")
    v8_tag = v8.url[%r{/download/(v[^/]+)/}, 1]
    install_action = File.read(".github/actions/install/action.yml")
    odie "Update the libc_v8 resources for this release" unless install_action.include?("default: '#{v8_tag}'")

    ENV["CARGO_NET_OFFLINE"] = "true"
    args = %W[
      -Doptimize=fast
      -Dcpu=#{Hardware.zig_cpu(ENV.effective_arch)}
      -Dprebuilt_v8_path=#{v8.cached_download}
    ]
    args << "-Dversion=#{version}" if build.stable?

    # The path of the snapshot is relative to the source file that embeds it.
    system "zig", "build", *args, "snapshot_creator", "--", "src/snapshot.bin"
    system "zig", "build", *args, "-Dsnapshot_path=../../snapshot.bin"
    bin.install "zig-out/bin/lightpanda"
  end

  test do
    ENV["LIGHTPANDA_DISABLE_TELEMETRY"] = "true"

    assert_match version.to_s, shell_output("#{bin}/lightpanda version 2>&1")

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"brew","version":"1.0.0"}}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
    output = pipe_output("#{bin}/lightpanda mcp 2>/dev/null", json, 0)
    assert_match(/"name":\s*"lightpanda"/, output)
    assert_match(/"name":\s*"goto"/, output)
  end
end
