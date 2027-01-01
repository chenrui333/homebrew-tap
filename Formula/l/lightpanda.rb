class Lightpanda < Formula
  desc "Headless browser designed for AI and automation"
  homepage "https://github.com/lightpanda-io/browser"
  url "https://github.com/lightpanda-io/browser/archive/refs/tags/1.0.12.tar.gz"
  sha256 "972e328d63b56fcc24fb6569d60193b179743e94d1c40e4e0995a29af0f44bd6"
  license "AGPL-3.0-or-later"
  head "https://github.com/lightpanda-io/browser.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e612f7c08644f5380f2dc44dc22c76a748b2bcaf576b5b942b2c71c34b6bf5d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1b5f3ca441aeab566563bc6ebbeb58778055468cebe6b809cf11d19649fba95c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c64f24cb3adb6c4d0d0f87b5c67389fe4a3d2063272bbc0c286e643193f309df"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "893aef519489cfd1d4554e9e358753b0c5867921a81c0eb41791fa95251a8d28"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1d413e2723831dbe6dbb820c475cee39622974c3f0867f4b43f53370a34d75d6"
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
