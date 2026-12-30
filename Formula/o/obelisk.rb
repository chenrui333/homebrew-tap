class Obelisk < Formula
  desc "Durable and deterministic workflow engine"
  homepage "https://github.com/obeli-sk/obelisk"
  url "https://github.com/obeli-sk/obelisk/archive/refs/tags/v0.44.0.tar.gz"
  sha256 "e7ba833db40c7b9a772f766d8765f331f5e2933e4273fffd95ae564778f7f708"
  license "AGPL-3.0-only"
  head "https://github.com/obeli-sk/obelisk.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "92e5f5a3354ac7cc6d74a645c974cf1df8e872d4c08b9b699587723ac387272c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ebb4f1f746056628918f1273021b32728d2211067f307e7cb97fb80250a714f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6886d409286003e372d7ad12d771a07a05066e70da51cded028f02c1b37501c8"
    sha256 cellar: :any,                 arm64_linux:   "a12b484ea22306d830e8cdc8fd785899745a93d6f166ecb7ec5226fc728667a2"
    sha256 cellar: :any,                 x86_64_linux:  "027e9ec66161df2bec92631a67c99dd0c0b0188b998067599b7806a41351eb45"
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  # Prebuilt V8 for the locked `v8` crate (150.4.0 with `simdutf`); its build.rs downloads this otherwise.
  resource "rusty_v8" do
    on_macos do
      on_arm do
        url "https://github.com/denoland/rusty_v8/releases/download/v150.4.0/librusty_v8_simdutf_release_aarch64-apple-darwin.a.gz"
        sha256 "5aeffd8d5a0c1b79ac1d70af83d5b19099655fd9c645a794dc43f101f779838c"
      end
      on_intel do
        url "https://github.com/denoland/rusty_v8/releases/download/v150.4.0/librusty_v8_simdutf_release_x86_64-apple-darwin.a.gz"
        sha256 "a750271fec6b211457ed0a5cf7d2eab1924b265621a82da86ab959d6ff0823e4"
      end
    end
    on_linux do
      on_arm do
        url "https://github.com/denoland/rusty_v8/releases/download/v150.4.0/librusty_v8_simdutf_release_aarch64-unknown-linux-gnu.a.gz"
        sha256 "539e283815a396a5796f32858b42e517b858ebaaeaaad05d03290ee8c864a527"
      end
      on_intel do
        url "https://github.com/denoland/rusty_v8/releases/download/v150.4.0/librusty_v8_simdutf_release_x86_64-unknown-linux-gnu.a.gz"
        sha256 "f48762ca10d1f1fc605a441c5ae430ec8ce1e9e80f14d78fbc42cb878c30b476"
      end
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args

    # The default `embed-webui` feature pulls this OCI image in build.rs; prefetch its layer for
    # `OBELISK_EMBED_ASSETS_DIR`. The source pins the manifest, and the manifest pins the layer.
    reference = (buildpath/"crates/embedded-assets/webui-version.txt").read
    repo, digest = reference.match(%r{\Aoci://docker\.io/([^:@]+):[^@]+@sha256:(\h{64})\z})&.captures
    odie "Unexpected web UI reference: #{reference}" if digest.nil?

    token_url = "https://auth.docker.io/token?service=registry.docker.io&scope=repository:#{repo}:pull"
    token = JSON.parse(Utils.safe_popen_read("curl", "-fsSL", token_url)).fetch("token")
    manifest = Utils.safe_popen_read("curl", "-fsSL", "-H", "Authorization: Bearer #{token}",
                                     "-H", "Accept: application/vnd.oci.image.manifest.v1+json",
                                     "https://registry-1.docker.io/v2/#{repo}/manifests/sha256:#{digest}")
    odie "Web UI manifest checksum mismatch" if Digest::SHA256.hexdigest(manifest) != digest

    layer = JSON.parse(manifest).fetch("layers").last.fetch("digest").delete_prefix("sha256:")
    webui = buildpath/"embed-assets/webui.wasm"
    webui.dirname.mkpath
    system "curl", "-fsSL", "-H", "Authorization: Bearer #{token}", "-o", webui,
           "https://registry-1.docker.io/v2/#{repo}/blobs/sha256:#{layer}"
    odie "webui.wasm checksum mismatch" if webui.sha256 != layer
  end

  def install
    ENV["RUSTY_V8_ARCHIVE"] = resource("rusty_v8").cached_download
    ENV["OBELISK_EMBED_ASSETS_DIR"] = buildpath/"embed-assets"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/obelisk --version")
    output = shell_output("#{bin}/obelisk --not-a-real-option 2>&1", 2)
    assert_match "not-a-real-option", output
  end
end
