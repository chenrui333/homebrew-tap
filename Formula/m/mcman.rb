class Mcman < Formula
  desc "Powerful Minecraft Server Manager CLI"
  homepage "https://mcman.deniz.blue/"
  url "https://github.com/deniz-blue/mcman/archive/refs/tags/0.4.5.tar.gz"
  sha256 "eed1795604826be9018d00965c34031e2b7e2a25f01ea928066d37816fba4e13"
  license "GPL-3.0-only"
  revision 1
  head "https://github.com/deniz-blue/mcman.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4c6a69fc49d48ded50059ff37ca1ffe32f6e0591fe056f52d017f9d024a1bfca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "30e350c48b810d9630dfe992e9ae11e5e17a85527439d0ca98b36ffc3f7e445b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "44d4bb22e5305301b755a1cea8f13b76b9e394a1a13a293c3ecc6019aa24d856"
    sha256 cellar: :any,                 arm64_linux:   "ff5fc5eb089d13dc78da71c6015df2d527885118f37627813dcd5d1d8c4efef0"
    sha256 cellar: :any,                 x86_64_linux:  "c513d535d45808590972c96d9c4ed8b2b9909a1090b62d1db022270451b8e895"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "update", "-p", "time"
    odie "Remove time crate update line!" if version > "0.4.5"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Upstream moved, but the files that `mcman env` writes run programs from the old name.
    inreplace "res/default_dockerfile", "ghcr.io/paradigmmc/mcman", "ghcr.io/deniz-blue/mcman"
    inreplace %w[Cargo.toml res/workflows/packwiz.yml res/workflows/test.yml],
              "https://github.com/ParadigmMC/mcman", "https://github.com/deniz-blue/mcman"

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcman --version")

    (testpath/"server.toml").write <<~TOML
      [[clientsidemods]]
      type = "modrinth"
      id = "3dskinlayers"
      version = "JHapWF9O"
      optional = true
      desc = "It adds 3D skin layers :moyai:"
    TOML

    assert_match "Type   : Vanilla", shell_output("#{bin}/mcman info")

    (testpath/".github/workflows").mkpath
    system bin/"mcman", "env", "docker"
    assert_match "FROM ghcr.io/deniz-blue/mcman:latest", (testpath/"Dockerfile").read
    %w[test packwiz].each do |workflow|
      system bin/"mcman", "env", workflow
      assert_match "https://github.com/deniz-blue/mcman/releases", (testpath/".github/workflows/#{workflow}.yml").read
    end
  end
end
