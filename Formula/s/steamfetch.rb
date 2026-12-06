class Steamfetch < Formula
  desc "Display Steam stats in the terminal"
  homepage "https://github.com/unhappychoice/steamfetch"
  url "https://github.com/unhappychoice/steamfetch/archive/refs/tags/v0.5.8.tar.gz"
  sha256 "891fddcbd0542c628d40d68c03f2b1e9604d73de9df91d010de6a8e195088e53"
  license "ISC"
  revision 1
  head "https://github.com/unhappychoice/steamfetch.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "36be0b868d295b858c11e094c3764bc569b42e96b90d5c60a1afa49f94e3d04f"
    sha256 cellar: :any, arm64_tahoe:   "c07d93a6fa6c21c95927bba1b43b939ffb26ede7c8ca2c20fdd2e7fdff788472"
    sha256 cellar: :any, arm64_sequoia: "e602fad79b38c16793e7104adff070dc930548e51fb19b04938ba33086ac121c"
    sha256 cellar: :any, arm64_linux:   "d8ad968a3c61c995762f6adb17757bf5baa0c0f279164a58d91eaab1596bb561"
    sha256 cellar: :any, x86_64_linux:  "6508a8b6846eef8e882dd9a4a9d60098687d33e7073c86fb864bc1aa7b65b1ee"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["CARGO_TARGET_DIR"] = buildpath/"target"
    system "cargo", "install", *std_cargo_args

    # Cargo 1.100 changed the package/hash layout of intermediate build directories.
    steam_api = buildpath.glob("target/**/#{shared_library("libsteam_api")}").first
    raise "libsteam_api artifact not found" if steam_api.nil?

    (lib/"steamfetch").install steam_api

    if OS.mac?
      MachO::Tools.change_dylib_id(
        "#{lib}/steamfetch/libsteam_api.dylib",
        "@rpath/libsteam_api.dylib",
      )
      MachO::Tools.change_install_name(
        bin/"steamfetch",
        "@loader_path/libsteam_api.dylib",
        "@rpath/libsteam_api.dylib",
      )
      system "/usr/bin/codesign", "-f", "-s", "-", bin/"steamfetch"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/steamfetch --version")

    ENV["NO_COLOR"] = "1"
    output = shell_output("#{bin}/steamfetch --demo")
    assert_match "unhappychoice", output
  end
end
