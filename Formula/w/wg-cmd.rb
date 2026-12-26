class WgCmd < Formula
  desc "TUI for managing WireGuard configuration files"
  homepage "https://github.com/AndrianBdn/wg-cmd"
  url "https://github.com/AndrianBdn/wg-cmd/archive/refs/tags/v0.1.11.tar.gz"
  sha256 "296342208726629c20e1990b03536ef56fe542d370840f091bdcf24f53b82ec7"
  license "MIT"
  head "https://github.com/AndrianBdn/wg-cmd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3cf428cb333b9a24157bdb37982be0955e31bbcd269a163831454803fc290ca9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bce35413b8d07f5bdcc3ba5fe60b58ca83f5cd9463ec6595cabc9627b12777bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bce35413b8d07f5bdcc3ba5fe60b58ca83f5cd9463ec6595cabc9627b12777bd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "39f1f9887b3a6e04bce5127fe2a4e5d10cb55be08e63517ea44003baaab9293d"
    sha256 cellar: :any,                 x86_64_linux:  "52428f7f9032f0037f511780f4551dada1a0bdcb5f4c0fea297c6dd484891dc1"
  end

  depends_on "go" => :build
  depends_on "wireguard-tools"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X main.Version=#{version} -X main.Build=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:)
  end

  def caveats
    on_macos do
      <<~EOS
        The setup wizard checks for Linux tools. To run it on macOS, set:
          export WG_CMD_NO_DEPS=1
      EOS
    end
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    server_key = shell_output("wg genkey").strip
    server_public_key = pipe_output("wg pubkey", server_key, 0).strip
    peer_key = shell_output("wg genkey").strip
    peer_public_key = pipe_output("wg pubkey", peer_key, 0).strip

    (testpath/"wgc-wg77/0001-server.toml").write <<~TOML
      Interface = "wg77"
      Address4 = "10.72.144.1/20"
      Address6 = "fd7b:7e45:5bf7::1/64"
      PrivateKey = "#{server_key}"
      PublicKey = "#{server_public_key}"
      ListenPort = 51820
      ClientRoute = "0.0.0.0/0"
      ClientServerEndpoint = "198.51.100.33"
    TOML
    (testpath/"wgc-wg77/0002-alice.toml").write <<~TOML
      PublicKey = "#{peer_public_key}"
      PrivateKey = "#{peer_key}"
    TOML

    ENV["WG_CMD_DIR"] = testpath.to_s
    assert_match "Successfully wrote WireGuard config", shell_output("#{bin}/wg-cmd wg77 make")
    config = (testpath/"wg77.conf").read
    assert_match "PrivateKey = #{server_key}", config
    assert_match "# peer alice", config
    assert_match "PublicKey = #{peer_public_key}", config
    assert_match "AllowedIPs = 10.72.144.2/32", config

    assert_match "Unable to load interface wg78", shell_output("#{bin}/wg-cmd wg78 make", 1)
  end
end
